'use strict';

// Riconoscimento vocale di LEO nel browser, tutto sul dispositivo.
// - Motore: Vosk (vosk-browser 0.0.8, Apache-2.0) con il modello italiano
//   vosk-model-small-it-0.22 (Apache-2.0), serviti dal sito di LEO.
// - Il modello si scarica SOLO quando l'app lo chiede, dopo la conferma del
//   genitore, e resta nella copia del browser "leo-voce".
// - Libreria e modello vengono caricati dalla copia (blob): né il motore né
//   il suo worker fanno richieste di rete. L'audio resta in memoria e il
//   microfono si spegne allo stop.

(function () {
  const CACHE = 'leo-voce';
  const VOSK = 'voce/vosk-0.0.8.js';
  const MODEL = 'voce/vosk-model-small-it-0.22.tar.gz';
  const MODEL_BYTES = 49546181;
  const MODEL_SHA256 = 'ceeabd7bf66c8a90a6780b54fb6d00ac766e182269fbc430b5d23a6b58cb7842';

  const abs = (p) => new URL(p, document.baseURI).href;
  let model = null;
  let session = null;

  function support() {
    if (typeof WebAssembly !== 'object') return 'wasm';
    if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) return 'microphone';
    if (!(window.AudioContext || window.webkitAudioContext)) return 'audio';
    if (!window.caches || !window.crypto || !crypto.subtle) return 'storage';
    return '';
  }

  async function modelReady() {
    const cache = await caches.open(CACHE);
    return !!(await cache.match(abs(MODEL))) && !!(await cache.match(abs(VOSK)));
  }

  async function fetchAll(url, onBytes) {
    const res = await fetch(url, { cache: 'no-store' });
    if (!res.ok) throw new Error('download ' + res.status);
    const reader = res.body.getReader();
    const parts = [];
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      parts.push(value);
      onBytes(value.length);
    }
    return new Blob(parts);
  }

  async function sha256(blob) {
    const hash = await crypto.subtle.digest('SHA-256', await blob.arrayBuffer());
    return Array.from(new Uint8Array(hash), (b) => b.toString(16).padStart(2, '0')).join('');
  }

  // Restituisce '' se tutto va bene, altrimenti il motivo ('integrity',
  // 'network'): da Dart è più affidabile di un errore JavaScript.
  async function download(onProgress) {
    try {
      await downloadAll(onProgress);
      return '';
    } catch (e) {
      return e && e.message === 'integrity' ? 'integrity' : 'network';
    }
  }

  async function downloadAll(onProgress) {
    navigator.storage && navigator.storage.persist && navigator.storage.persist();
    const total = MODEL_BYTES + 5900000;
    let done = 0;
    const tick = (n) => { done += n; onProgress(Math.min(done / total, 0.99)); };
    const lib = await fetchAll(abs(VOSK), tick);
    const data = await fetchAll(abs(MODEL), tick);
    if (data.size !== MODEL_BYTES || (await sha256(data)) !== MODEL_SHA256) {
      throw new Error('integrity');
    }
    const cache = await caches.open(CACHE);
    await cache.put(abs(VOSK), new Response(lib, { headers: { 'content-type': 'text/javascript' } }));
    await cache.put(abs(MODEL), new Response(data, { headers: { 'content-type': 'application/gzip' } }));
    onProgress(1);
  }

  async function remove() {
    release();
    model = null;
    await caches.delete(CACHE);
    await dropVoskCopies();
  }

  // Vosk salvava a ogni caricamento una copia estratta del modello (91 MB)
  // nel database "/vosk", sempre con un nome nuovo, e le rileggeva TUTTE in
  // memoria: dopo qualche avvio Safari su iPhone chiudeva la pagina. LEO ha
  // già il modello nella sua copia: questo database si cancella e non si usa.
  // Non contiene dati del bambino.
  function dropVoskCopies() {
    return new Promise((resolve) => {
      try {
        const req = indexedDB.deleteDatabase('/vosk');
        req.onsuccess = req.onerror = req.onblocked = () => resolve();
        setTimeout(resolve, 5000);
      } catch (_) {
        resolve();
      }
    });
  }
  const dropped = dropVoskCopies();

  // Correzioni al codice del worker di Vosk 0.0.8, fatte in memoria (il file
  // originale resta intatto): niente database, e i file del modello si
  // tolgono dalla memoria appena Vosk li ha letti.
  const WORKER_PATCHES = [
    ['return this.Vosk.syncFilesystem(true);', ''],
    ['return this.Vosk.syncFilesystem(false);', ''],
    [
      'this.model = new this.Vosk.Model(modelPath);',
      `this.model = new this.Vosk.Model(modelPath);
       const FS = this.Vosk.FS;
       const clear = (dir) => FS.readdir(dir).forEach((n) => {
         if (n === '.' || n === '..') return;
         const f = dir + '/' + n;
         if (FS.isDir(FS.stat(f).mode)) clear(f); else FS.unlink(f);
       });
       clear(modelPath);`,
    ],
  ];

  function patchWorker(body) {
    for (const [from, to] of WORKER_PATCHES) {
      if (body.split(from).length !== 2) throw new Error('vosk-patch');
      body = body.replace(from, () => to);
    }
    return body;
  }

  // Libreria Vosk con il worker corretto, come indirizzo temporaneo.
  async function voskScript() {
    const cache = await caches.open(CACHE);
    const hit = await cache.match(abs(VOSK));
    if (!hit) throw new Error('missing');
    const hook = 'var blob = new Blob([body],';
    const lib = await hit.text();
    if (lib.split(hook).length !== 2) throw new Error('vosk-patch');
    const fixed = lib.replace(hook, () => 'body = window.leoVoce.patchWorker(body); ' + hook);
    return URL.createObjectURL(new Blob([fixed], { type: 'text/javascript' }));
  }

  async function fromCache(path) {
    const cache = await caches.open(CACHE);
    const hit = await cache.match(abs(path));
    if (!hit) throw new Error('missing');
    return URL.createObjectURL(await hit.blob());
  }

  async function init() {
    if (model) return;
    await dropped;
    if (!window.Vosk) {
      const src = await voskScript();
      await new Promise((resolve, reject) => {
        const s = document.createElement('script');
        s.src = src;
        s.onload = resolve;
        s.onerror = () => reject(new Error('vosk'));
        document.head.appendChild(s);
      });
      URL.revokeObjectURL(src);
    }
    const url = await fromCache(MODEL);
    try {
      model = await window.Vosk.createModel(url, -1);
    } finally {
      URL.revokeObjectURL(url);
    }
  }

  // Da chiamare subito dentro il tocco del genitore: su iPhone l'audio si
  // può avviare solo così.
  // Restituisce '' quando il microfono ascolta, altrimenti il motivo
  // ('denied' se il permesso è negato, 'microphone' per altri problemi).
  function start(onPartial) {
    if (!model || session) return Promise.resolve('microphone');
    const ctx = new (window.AudioContext || window.webkitAudioContext)();
    const s = { ctx, stream: null, source: null, node: null, rec: null, texts: [], wait: null };
    session = s;
    return (async () => {
      try {
        await ctx.resume();
        s.stream = await navigator.mediaDevices.getUserMedia({
          audio: { echoCancellation: true, noiseSuppression: true, channelCount: 1 },
          video: false,
        });
        if (session !== s) { stopTracks(s); return 'microphone'; }
        const rec = new model.KaldiRecognizer(ctx.sampleRate);
        rec.on('partialresult', (m) => onPartial([...s.texts, m.result.partial].join(' ').trim()));
        rec.on('result', (m) => {
          if (m.result.text) s.texts.push(m.result.text);
          onPartial(s.texts.join(' '));
          if (s.wait) s.wait();
        });
        s.rec = rec;
        s.source = ctx.createMediaStreamSource(s.stream);
        s.node = ctx.createScriptProcessor(4096, 1, 1);
        const mute = ctx.createGain();
        mute.gain.value = 0;
        s.node.onaudioprocess = (e) => rec.acceptWaveform(e.inputBuffer);
        s.source.connect(s.node);
        s.node.connect(mute);
        mute.connect(ctx.destination);
        return '';
      } catch (e) {
        session = null;
        stopTracks(s);
        ctx.close();
        leaveRecording();
        return e && e.name === 'NotAllowedError' ? 'denied' : 'microphone';
      }
    })();
  }

  function stopTracks(s) {
    if (s.stream) s.stream.getTracks().forEach((t) => t.stop());
  }

  // Su iPhone, spento il microfono, l'audio può restare in modalità
  // "registrazione": la voce di LEO esce muta o debolissima. Passare da
  // "playback" e tornare ad "auto" lo riporta all'altoparlante. Resta "auto":
  // la modalità silenziosa del telefono continua a valere, e il microfono
  // può riaccendersi ("playback" lo impedirebbe).
  function leaveRecording() {
    const a = navigator.audioSession;
    if (!a || session) return;
    try {
      a.type = 'playback';
      a.type = 'auto';
    } catch (_) { /* Safari vecchi: niente da fare */ }
  }

  async function stop() {
    const s = session;
    session = null;
    if (!s) return '';
    if (s.node) s.node.onaudioprocess = null;
    if (s.source) s.source.disconnect();
    if (s.node) s.node.disconnect();
    stopTracks(s); // microfono spento subito
    if (s.rec) {
      await new Promise((resolve) => {
        s.wait = resolve;
        s.rec.retrieveFinalResult();
        setTimeout(resolve, 3000);
      });
      s.rec.remove();
    }
    await s.ctx.close();
    leaveRecording();
    return s.texts.join(' ').trim();
  }

  function release() {
    if (session) stop();
    if (model) { model.terminate(); model = null; }
  }

  window.leoVoce = { support, modelReady, download, remove, init, start, stop, release, patchWorker, modelBytes: MODEL_BYTES };
})();

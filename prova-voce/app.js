// Pagina di prova voce di LEO (Fase 1 del piano Voice): confronta due motori
// di riconoscimento che girano interamente nel browser. Nessun audio viene
// salvato o inviato; niente viene scritto nel diario.

const CACHE = 'leo-prova-voce';
const base = new URL('./', location.href);
const abs = (p) => new URL(p, base).href;

// Le 20 frasi da leggere (esempi del piano + frasi tipiche del diario).
const PHRASES = [
  'Ha bevuto 120 ml di latte artificiale',
  'Ha dormito dalle 10 alle 11',
  'Ha fatto pipì e cacca',
  "Quando ha mangiato l'ultima volta?",
  'Registra una poppata alle 10:30, 15 minuti a sinistra e 10 a destra',
  'Biberon da 90 ml di latte materno',
  'Pannolino solo pipì',
  'Inizia la poppata a destra',
  'Fine poppata',
  'Si è addormentato alle 14',
  'Si è svegliato adesso',
  "Ha fatto la cacca mezz'ora fa",
  'Quanto ha bevuto oggi?',
  'Quanti pannolini ha fatto ieri?',
  'Ha bevuto 150 ml e poi ha fatto la pipì',
  'Poppata di venti minuti a sinistra',
  "Ha dormito un'ora e mezza dalle 13",
  'Biberon da 60 ml alle 8 di sera',
  'Da quanto dorme?',
  'Apri i vaccini',
];

const ENGINES = {
  whisper: {
    name: 'Whisper tiny',
    files: [
      'vendor/transformers.min.js',
      'vendor/ort-wasm-simd-threaded.asyncify.mjs',
      'vendor/ort-wasm-simd-threaded.asyncify.wasm',
      'models/whisper-tiny/config.json',
      'models/whisper-tiny/generation_config.json',
      'models/whisper-tiny/preprocessor_config.json',
      'models/whisper-tiny/tokenizer.json',
      'models/whisper-tiny/tokenizer_config.json',
      'models/whisper-tiny/onnx/encoder_model_quantized.onnx',
      'models/whisper-tiny/onnx/decoder_model_merged_quantized.onnx',
    ],
    instance: null,
  },
  vosk: {
    name: 'Vosk italiano',
    files: ['vendor/vosk.js', 'models/vosk/vosk-model-small-it.tar.gz'],
    instance: null,
  },
};

const $ = (id) => document.getElementById(id);
let selected = null;
let phraseIndex = 0;
const results = JSON.parse(localStorage.getItem('leo-prova-voce-risultati') || '[]');

// ------------------------------------------------------------- Errori

function showError(msg) {
  const box = $('error');
  box.style.display = 'block';
  box.textContent += `${new Date().toLocaleTimeString()} ${msg}\n`;
}
window.addEventListener('error', (e) => showError(e.message));
window.addEventListener('unhandledrejection', (e) => showError(String(e.reason?.message || e.reason)));

// ------------------------------------------------ Rete e service worker

function updateNet() { $('net').textContent = navigator.onLine ? 'online' : 'OFFLINE'; }
addEventListener('online', updateNet);
addEventListener('offline', updateNet);
updateNet();

// Richieste verso altri siti viste dalla pagina (oltre a quelle bloccate).
new PerformanceObserver((list) => {
  for (const e of list.getEntries()) {
    if (!e.name.startsWith(location.origin) && !e.name.startsWith('blob:') && !e.name.startsWith('data:')) {
      showError(`Richiesta esterna: ${e.name}`);
    }
  }
}).observe({ type: 'resource', buffered: true });

async function setupServiceWorker() {
  if (!('serviceWorker' in navigator)) throw new Error('Service worker non disponibile');
  navigator.serviceWorker.addEventListener('message', (e) => {
    if (e.data?.type === 'blocked') $('blocked').textContent = e.data.blocked;
  });
  const reg = await navigator.serviceWorker.register('sw.js');
  await navigator.serviceWorker.ready;
  // Online la pagina sta sotto /leo-app/, dove c'è anche il service worker
  // dell'app: si aspetta che comandi il NOSTRO, così i modelli non finiscono
  // anche nella copia dell'app.
  const ours = () => navigator.serviceWorker.controller?.scriptURL === reg.active?.scriptURL;
  while (!ours()) {
    await new Promise((r) => navigator.serviceWorker.addEventListener('controllerchange', r, { once: true }));
  }
  $('sw').textContent = 'sì';
  navigator.serviceWorker.controller.postMessage('stats');
  // Chiede al browser di non cancellare i modelli quando serve spazio.
  navigator.storage?.persist?.();
}

// -------------------------------------------------------- Download

async function isDownloaded(engine) {
  const cache = await caches.open(CACHE);
  for (const f of engine.files) if (!(await cache.match(abs(f)))) return false;
  return true;
}

async function download(engine, progress) {
  const cache = await caches.open(CACHE);
  const missing = [];
  for (const f of engine.files) if (!(await cache.match(abs(f)))) missing.push(f);
  let done = 0;
  const sizes = await Promise.all(missing.map(async (f) => {
    const r = await fetch(abs(f), { method: 'HEAD', cache: 'no-store' });
    return Number(r.headers.get('content-length') || 0);
  }));
  const total = sizes.reduce((a, b) => a + b, 0) || 1;
  for (const f of missing) {
    const res = await fetch(abs(f), { cache: 'no-store' });
    if (!res.ok) throw new Error(`Download fallito: ${f} (${res.status})`);
    const reader = res.body.getReader();
    const parts = [];
    for (;;) {
      const { done: end, value } = await reader.read();
      if (end) break;
      parts.push(value);
      done += value.length;
      progress(done / total);
    }
    const type = res.headers.get('content-type') || 'application/octet-stream';
    await cache.put(abs(f), new Response(new Blob(parts, { type }), { headers: { 'content-type': type } }));
  }
  progress(1);
}

// --------------------------------------------------------- Motori

async function loadWhisper() {
  const { pipeline, env } = await import('./vendor/transformers.min.js');
  env.allowRemoteModels = false;
  env.allowLocalModels = true;
  // Percorso senza 'http(s)://': altrimenti la libreria salta i file locali.
  env.localModelPath = new URL('models/', base).pathname;
  env.useBrowserCache = false;
  env.backends.onnx.wasm.wasmPaths = abs('vendor/');
  env.backends.onnx.wasm.numThreads = 1;
  env.backends.onnx.wasm.proxy = false;
  const asr = await pipeline('automatic-speech-recognition', 'whisper-tiny', {
    dtype: 'q8',
    device: 'wasm',
  });
  return {
    streaming: false,
    async transcribe(samples16k) {
      const out = await asr(samples16k, { language: 'italian', task: 'transcribe' });
      return out.text.trim();
    },
  };
}

async function loadVosk() {
  await new Promise((resolve, reject) => {
    if (window.Vosk) return resolve();
    const s = document.createElement('script');
    s.src = abs('vendor/vosk.js');
    s.onload = resolve;
    s.onerror = () => reject(new Error('vosk.js non caricato'));
    document.head.appendChild(s);
  });
  // Il modello passa dalla copia locale come blob: il worker di Vosk non
  // deve fare richieste di rete.
  const res = await fetch(abs('models/vosk/vosk-model-small-it.tar.gz'));
  const url = URL.createObjectURL(await res.blob());
  const model = await window.Vosk.createModel(url, -1);
  return { streaming: true, model };
}

async function prepare(key, card) {
  const engine = ENGINES[key];
  const state = card.querySelector('[data-role=state]');
  const bar = card.querySelector('[data-role=progress]');
  const btn = card.querySelector('[data-role=prepare]');
  btn.disabled = true;
  try {
    if (!(await isDownloaded(engine))) {
      bar.hidden = false;
      state.textContent = 'Scarico…';
      await download(engine, (p) => {
        bar.value = p;
        state.textContent = `Scarico… ${Math.round(p * 100)}%`;
      });
      bar.hidden = true;
    }
    state.textContent = 'Preparo il motore…';
    const t0 = performance.now();
    engine.instance = key === 'whisper' ? await loadWhisper() : await loadVosk();
    const ms = Math.round(performance.now() - t0);
    state.textContent = `Pronto (avvio in ${(ms / 1000).toFixed(1)} s)`;
    select(key);
  } catch (e) {
    state.textContent = 'Errore';
    showError(`${engine.name}: ${e.message || e}`);
  } finally {
    btn.disabled = false;
  }
}

function select(key) {
  selected = key;
  document.querySelectorAll('.engine').forEach((c) => c.classList.toggle('selected', c.dataset.engine === key));
  $('mic').disabled = !ENGINES[key].instance;
  $('mic').textContent = ENGINES[key].instance ? 'Premi e parla' : 'Prepara il motore';
}

// ------------------------------------------------------- Microfono

let session = null;

async function startListening() {
  const engine = ENGINES[selected];
  const ctx = new (window.AudioContext || window.webkitAudioContext)();
  await ctx.resume();
  const stream = await navigator.mediaDevices.getUserMedia({
    audio: { echoCancellation: true, noiseSuppression: true, channelCount: 1 },
    video: false,
  });
  const source = ctx.createMediaStreamSource(stream);
  const node = ctx.createScriptProcessor(4096, 1, 1);
  const mute = ctx.createGain();
  mute.gain.value = 0;
  const chunks = [];
  const s = { ctx, stream, source, node, mute, chunks, texts: [], recognizer: null, finalWait: null };

  if (engine.instance.streaming) {
    const rec = new engine.instance.model.KaldiRecognizer(ctx.sampleRate);
    rec.on('partialresult', (m) => { $('partial').textContent = m.result.partial; });
    rec.on('result', (m) => {
      if (m.result.text) s.texts.push(m.result.text);
      if (s.finalWait) s.finalWait();
    });
    s.recognizer = rec;
    node.onaudioprocess = (e) => rec.acceptWaveform(e.inputBuffer);
  } else {
    node.onaudioprocess = (e) => chunks.push(new Float32Array(e.inputBuffer.getChannelData(0)));
  }
  source.connect(node);
  node.connect(mute);
  mute.connect(ctx.destination);
  session = s;
}

async function stopListening() {
  const s = session;
  session = null;
  const tStop = performance.now();
  s.node.onaudioprocess = null;
  s.source.disconnect();
  s.node.disconnect();
  s.stream.getTracks().forEach((t) => t.stop()); // microfono spento subito
  let text;
  if (s.recognizer) {
    await new Promise((resolve) => {
      s.finalWait = resolve;
      s.recognizer.retrieveFinalResult();
      setTimeout(resolve, 3000);
    });
    s.recognizer.remove();
    text = s.texts.join(' ').trim();
  } else {
    $('final').textContent = 'Elaboro…';
    await new Promise((r) => setTimeout(r, 30)); // lascia aggiornare lo schermo
    const samples = await to16k(s.chunks, s.ctx.sampleRate);
    text = await ENGINES.whisper.instance.transcribe(samples);
  }
  await s.ctx.close();
  return { text, ms: Math.round(performance.now() - tStop) };
}

async function to16k(chunks, rate) {
  const len = chunks.reduce((a, c) => a + c.length, 0);
  const all = new Float32Array(len);
  let o = 0;
  for (const c of chunks) { all.set(c, o); o += c.length; }
  if (rate === 16000 || len === 0) return all;
  const outLen = Math.ceil((len * 16000) / rate);
  const oc = new OfflineAudioContext(1, outLen, 16000);
  const buf = oc.createBuffer(1, len, rate);
  buf.copyToChannel(all, 0);
  const src = oc.createBufferSource();
  src.buffer = buf;
  src.connect(oc.destination);
  src.start();
  return (await oc.startRendering()).getChannelData(0);
}

$('mic').addEventListener('click', async () => {
  const mic = $('mic');
  try {
    if (!session) {
      mic.disabled = true;
      $('partial').textContent = '';
      $('final').textContent = '';
      $('timing').textContent = '';
      await startListening();
      mic.textContent = 'Stop';
      mic.classList.add('listening');
      mic.disabled = false;
    } else {
      mic.disabled = true;
      mic.classList.remove('listening');
      mic.textContent = 'Elaboro…';
      const { text, ms } = await stopListening();
      $('partial').textContent = '';
      $('final').textContent = text || '(nessun testo)';
      $('timing').textContent = `Testo pronto ${ms} ms dopo lo stop · ${navigator.onLine ? 'online' : 'OFFLINE'}`;
      results.push({ n: phraseIndex + 1, engine: ENGINES[selected].name, expected: PHRASES[phraseIndex], text, ms, offline: !navigator.onLine });
      saveResults();
      mic.textContent = 'Premi e parla';
      mic.disabled = false;
    }
  } catch (e) {
    session = null;
    mic.classList.remove('listening');
    mic.textContent = 'Premi e parla';
    mic.disabled = false;
    showError(`Microfono: ${e.message || e}`);
  }
});

// ------------------------------------------------- Frasi e risultati

function showPhrase() {
  $('phraseNum').textContent = phraseIndex + 1;
  $('phrase').textContent = `«${PHRASES[phraseIndex]}»`;
}
$('phraseTot').textContent = PHRASES.length;
$('prev').onclick = () => { phraseIndex = (phraseIndex + PHRASES.length - 1) % PHRASES.length; showPhrase(); };
$('next').onclick = () => { phraseIndex = (phraseIndex + 1) % PHRASES.length; showPhrase(); };

function saveResults() {
  localStorage.setItem('leo-prova-voce-risultati', JSON.stringify(results));
  $('results').innerHTML = '';
  for (const r of results.slice().reverse()) {
    const tr = document.createElement('tr');
    for (const v of [r.n, r.engine + (r.offline ? ' ✈' : ''), r.text, r.ms]) {
      const td = document.createElement('td');
      td.textContent = v;
      tr.appendChild(td);
    }
    $('results').appendChild(tr);
  }
}

$('copy').onclick = async () => {
  const lines = results.map((r) => [r.n, r.engine, r.offline ? 'offline' : 'online', r.ms, r.expected, r.text].join(' | '));
  const text = `Prova voce LEO · ${navigator.userAgent}\n${lines.join('\n')}`;
  try {
    await navigator.clipboard.writeText(text);
    $('copy').textContent = 'Copiato';
  } catch {
    showError('Copia non riuscita: tieni premuto sul testo qui sotto per copiarlo.');
    showError(text);
  }
};

$('reset').onclick = async () => {
  if (!confirm('Cancellare modelli e risultati di questa pagina di prova?')) return;
  await caches.delete(CACHE);
  localStorage.removeItem('leo-prova-voce-risultati');
  location.reload();
};

// ------------------------------------------------------------ Avvio

document.querySelectorAll('.engine').forEach((card) => {
  const key = card.dataset.engine;
  card.querySelector('[data-role=prepare]').onclick = () => prepare(key, card);
  card.querySelector('[data-role=select]').onclick = () => select(key);
});

showPhrase();
saveResults();
setupServiceWorker()
  .then(async () => {
    for (const [key, engine] of Object.entries(ENGINES)) {
      if (await isDownloaded(engine)) {
        document.querySelector(`.engine[data-engine=${key}] [data-role=state]`).textContent =
          'Scaricato · premi "Scarica e prepara" per avviarlo';
      }
    }
  })
  .catch((e) => showError(e.message));

// Solo per il controllo automatico sul PC (nessun effetto per l'utente).
window.__leoProva = { ENGINES, to16k };

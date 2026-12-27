'use strict';

// Risposta vocale di LEO: usa la sintesi vocale già presente nel telefono
// o nel computer (speechSynthesis del browser). Nessun file da scaricare,
// nessun servizio esterno: il testo non lascia il dispositivo quando la
// voce è "locale" (localService), e LEO sceglie quelle per prime.

(function () {
  const synth = window.speechSynthesis;
  const CANCEL_PAUSE = 250;
  const START_TIMEOUT = 2500;
  let current = null;
  let turn = 0;
  let lastCancel = 0;

  function isItalian(v) {
    return (v.lang || '').toLowerCase().startsWith('it');
  }

  function support() {
    if (!synth || !window.SpeechSynthesisUtterance) return 'tts';
    return '';
  }

  // Le voci arrivano in ritardo su alcuni browser (evento voiceschanged).
  function loadVoices() {
    return new Promise((resolve) => {
      const now = synth.getVoices();
      if (now.length) return resolve(now);
      const done = () => {
        synth.removeEventListener('voiceschanged', done);
        resolve(synth.getVoices());
      };
      synth.addEventListener('voiceschanged', done);
      setTimeout(done, 1500);
    });
  }

  // Solo voci italiane; prima quelle che lavorano sul dispositivo.
  async function voices() {
    if (support()) return [];
    const all = await loadVoices();
    return all
      .filter(isItalian)
      .sort((a, b) => Number(b.localService) - Number(a.localService))
      .map((v) => ({ name: v.name, lang: v.lang, local: !!v.localService }));
  }

  // Da chiamare dentro un tocco: su iPhone la prima frase deve partire da
  // un gesto del genitore, poi le successive sono permesse.
  function prime() {
    if (support()) return;
    const u = new SpeechSynthesisUtterance(' ');
    u.volume = 0;
    synth.speak(u);
  }

  // Restituisce una promessa che si chiude a fine lettura (o allo stop).
  // Safari su iPhone può perdere una frase lanciata subito dopo cancel():
  // si annulla solo se c'è qualcosa in corso, e in quel caso si aspetta un
  // attimo. Altrimenti si parla subito, dentro il tocco del genitore.
  function speak(text, voiceName, rate, volume) {
    if (support()) return Promise.resolve();
    stop();
    const mine = ++turn;
    const wait = Math.max(0, lastCancel + CANCEL_PAUSE - Date.now());
    return new Promise((resolve) => {
      const go = (withVoice) => {
        if (mine !== turn) return resolve();
        const u = new SpeechSynthesisUtterance(text);
        u.lang = 'it-IT';
        u.rate = rate;
        u.volume = volume;
        const v = withVoice && synth.getVoices().find((x) => x.name === voiceName && isItalian(x));
        if (v) u.voice = v;
        let started = false;
        const end = () => {
          if (current !== u) return resolve();
          current = null;
          resolve();
        };
        u.onstart = () => { started = true; };
        u.onend = end;
        u.onerror = end;
        current = u;
        if (synth.paused) synth.resume();
        synth.speak(u);
        // Frase rimasta in coda senza partire: un solo nuovo tentativo, con
        // la voce italiana predefinita. Poi ci si arrende: il testo è a schermo.
        setTimeout(() => {
          if (current !== u || started || synth.speaking) return;
          current = null;
          cancel();
          if (withVoice) setTimeout(() => go(false), CANCEL_PAUSE);
          else resolve();
        }, START_TIMEOUT);
      };
      if (wait) setTimeout(() => go(true), wait);
      else go(true);
    });
  }

  function cancel() {
    synth.cancel();
    lastCancel = Date.now();
  }

  function stop() {
    turn++;
    current = null;
    if (synth && (synth.speaking || synth.pending)) cancel();
  }

  // App in background o schermo spento: si smette di parlare.
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) stop();
  });

  window.leoParla = { support, voices, prime, speak, stop };
})();

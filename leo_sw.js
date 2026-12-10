'use strict';

// Service worker di LEO: tiene una copia dei file dell'app per aprirla
// anche senza rete. I dati del bambino NON passano di qui: stanno nel
// database del browser (IndexedDB) e questo file non li legge.
//
// Strategia "prima la rete": con la connessione si scarica sempre la
// versione aggiornata (e si rinnova la copia); senza, si usa la copia.
// Solo file di questo sito, solo richieste GET.

const CACHE = 'leo-app';

// File indispensabili per avviare l'app, salvati subito all'installazione.
// Il resto (motore grafico, font, icone) si aggiunge al primo uso: vedi il
// messaggio 'leo-cache' mandato da index.html.
const CORE = [
  './',
  'index.html',
  'flutter_bootstrap.js',
  'main.dart.js',
  'manifest.json',
  'favicon.png',
  'drift_worker.js',
  'sqlite3.wasm',
  'assets/FontManifest.json',
  'assets/AssetManifest.bin',
  'assets/AssetManifest.bin.json',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) => cache.addAll(CORE)).then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

function sameOrigin(url) {
  return new URL(url, self.location.href).origin === self.location.origin;
}

// Motore e modello vocale (decine di MB): li gestisce voce/leo_voce.js
// nella sua copia "leo-voce", solo dopo la conferma del genitore. Qui non
// vanno toccati, per non tenerne una seconda copia.
function isVoiceModel(url) {
  return new URL(url, self.location.href).pathname.includes('/voce/vosk');
}

async function store(request, response) {
  if (response && response.ok && response.type === 'basic') {
    const cache = await caches.open(CACHE);
    await cache.put(request, response.clone());
  }
  return response;
}

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET' || !sameOrigin(req.url) || isVoiceModel(req.url)) return;
  event.respondWith(
    fetch(req)
      .then((res) => store(req, res))
      .catch(async () => {
        const hit =
          (await caches.match(req)) ||
          (await caches.match(req, { ignoreSearch: true })) ||
          (req.mode === 'navigate' ? await caches.match('./') : undefined);
        return hit || Response.error();
      }),
  );
});

// index.html manda l'elenco dei file già caricati prima che questo service
// worker fosse attivo (al primo avvio), così vengono salvati anche quelli.
self.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || data.type !== 'leo-cache' || !Array.isArray(data.urls)) return;
  const urls = data.urls.filter((u) => sameOrigin(u) && !isVoiceModel(u));
  event.waitUntil(
    caches.open(CACHE).then((cache) =>
      Promise.all(
        urls.map(async (url) => {
          if (await cache.match(url)) return;
          try {
            await store(new Request(url), await fetch(url));
          } catch (_) {
            // Senza rete si riproverà al prossimo avvio.
          }
        }),
      ),
    ),
  );
});

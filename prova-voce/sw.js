'use strict';

// Service worker della pagina di prova voce.
// - File della pagina, librerie e modelli: dalla copia locale, così la prova
//   funziona in modalità aereo.
// - Qualsiasi richiesta verso altri siti viene BLOCCATA e contata: è la
//   prova che dalla pagina non esce niente (né audio né altro).

const CACHE = 'leo-prova-voce';
let blocked = 0;

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

function isLarge(url) {
  return url.pathname.includes('/models/') || url.pathname.includes('/vendor/');
}

self.addEventListener('fetch', (event) => {
  const req = event.request;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) {
    blocked++;
    broadcast();
    event.respondWith(Response.error());
    return;
  }
  if (req.method !== 'GET') return;
  if (isLarge(url)) {
    // Librerie e modelli non cambiano: prima la copia.
    event.respondWith(
      caches.match(req, { ignoreSearch: true }).then((hit) => hit || fetchAndStore(req)),
    );
  } else {
    // Pagina e codice: prima la rete (aggiornamenti), poi la copia.
    event.respondWith(fetchAndStore(req).catch(() => caches.match(req, { ignoreSearch: true })
      .then((hit) => hit || Response.error())));
  }
});

async function fetchAndStore(req) {
  const res = await fetch(req);
  if (res.ok && res.type === 'basic') {
    const cache = await caches.open(CACHE);
    await cache.put(req, res.clone());
  }
  return res;
}

async function broadcast() {
  for (const c of await self.clients.matchAll()) c.postMessage({ type: 'blocked', blocked });
}

self.addEventListener('message', (event) => {
  if (event.data === 'stats') event.source.postMessage({ type: 'blocked', blocked });
});

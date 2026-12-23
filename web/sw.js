// Friendex Offline-First PWA Service Worker
// Caches the entire Flutter Web shell, self-hosted CanvasKit, bundled pixel
// fonts, icons, and background image so Friendex works 100% in Airplane Mode.

const CACHE_NAME = 'friendex-offline-v1';

const CORE_ASSETS = [
  './',
  './index.html',
  './manifest.json',
  './flutter.js',
  './flutter_bootstrap.js',
  './main.dart.js',
  './icons/Icon-192.png',
  './icons/Icon-512.png',
  './assets/FontManifest.json',
  './assets/AssetManifest.bin',
  './assets/assets/images/bg_sky_meadow.jpg',
  './assets/assets/fonts/PressStart2P-Regular.ttf',
  './assets/assets/fonts/Silkscreen-Regular.ttf',
  './assets/assets/fonts/Silkscreen-Bold.ttf',
  './assets/assets/fonts/PixelifySans.ttf',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then(async (cache) => {
      await Promise.allSettled(
        CORE_ASSETS.map(async (url) => {
          try {
            const resp = await fetch(url, { cache: 'reload' });
            if (resp && resp.ok) {
              await cache.put(url, resp);
            }
          } catch (_) {
            // Ignore optional asset failures during precache
          }
        })
      );
    })
  );
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((k) => k !== CACHE_NAME)
          .map((k) => caches.delete(k))
      )
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;

  // For page navigations, try network first (to pick up new deploys) and
  // fall back immediately to cached index.html when offline.
  if (req.mode === 'navigate') {
    event.respondWith(
      fetch(req)
        .then((resp) => {
          if (resp && resp.ok) {
            const clone = resp.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put('./index.html', clone));
          }
          return resp;
        })
        .catch(async () => {
          const cached = await caches.match('./index.html');
          return cached || caches.match('./');
        })
    );
    return;
  }

  // For all same-origin static assets (main.dart.js, canvaskit.wasm, fonts,
  // images, icons), serve from cache first for instant offline reliability and
  // dynamically cache any newly requested engine/asset chunks.
  event.respondWith(
    caches.match(req).then((cached) => {
      const networkFetch = fetch(req)
        .then((resp) => {
          if (resp && resp.ok) {
            const clone = resp.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(req, clone));
          }
          return resp;
        })
        .catch(() => cached);

      return cached || networkFetch;
    })
  );
});

// Friendex Offline-First PWA Service Worker (v2)
// Caches the entire Flutter Web shell, self-hosted CanvasKit, bundled pixel
// fonts, icons, and background image so Friendex launches in Airplane Mode.

const CACHE_NAME = 'friendex-offline-v2';

const CORE_ASSETS = [
  '/',
  '/index.html',
  '/manifest.json',
  '/flutter.js',
  '/flutter_bootstrap.js',
  '/main.dart.js',
  '/canvaskit/canvaskit.js',
  '/canvaskit/canvaskit.wasm',
  '/icons/Icon-192.png',
  '/icons/Icon-512.png',
  '/assets/FontManifest.json',
  '/assets/AssetManifest.bin',
  '/assets/assets/images/bg_sky_meadow.jpg',
  '/assets/assets/fonts/PressStart2P-Regular.ttf',
  '/assets/assets/fonts/Silkscreen-Regular.ttf',
  '/assets/assets/fonts/Silkscreen-Bold.ttf',
  '/assets/assets/fonts/PixelifySans.ttf',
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

  // Never intercept the service worker script itself
  if (url.pathname === '/sw.js') return;

  // For page navigations (including iOS Home Screen launch at '/'),
  // try network first to pick up updates, and fall back to cached '/' or '/index.html'.
  if (req.mode === 'navigate') {
    event.respondWith(
      fetch(req)
        .then((resp) => {
          if (resp && resp.ok) {
            const clone1 = resp.clone();
            const clone2 = resp.clone();
            caches.open(CACHE_NAME).then((cache) => {
              cache.put('/', clone1);
              cache.put('/index.html', clone2);
            });
          }
          return resp;
        })
        .catch(async () => {
          const cache = await caches.open(CACHE_NAME);
          return (
            (await cache.match(req, { ignoreSearch: true })) ||
            (await cache.match('/')) ||
            (await cache.match('/index.html'))
          );
        })
    );
    return;
  }

  // Cache-first with background refresh for all same-origin static assets
  event.respondWith(
    caches.open(CACHE_NAME).then(async (cache) => {
      const cached = await cache.match(req, { ignoreSearch: true });
      const networkPromise = fetch(req)
        .then((resp) => {
          if (resp && resp.ok) {
            cache.put(req, resp.clone());
          }
          return resp;
        })
        .catch(() => cached);

      return cached || networkPromise;
    })
  );
});

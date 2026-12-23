// Memodex Offline-First PWA Service Worker (v6)
// Caches the entire Flutter Web shell, self-hosted CanvasKit, bundled Google Fonts
// static TTFs, Memodex logo + unified sky-and-grass background + cloud capybara mascot,
// AND Google Fonts CDN responses so Press Start 2P, Silkscreen, and Pixelify Sans work
// identically online and offline (including Airplane Mode).

const CACHE_NAME = 'memodex-offline-v6';

const CORE_ASSETS = [
  '/',
  '/index.html',
  '/manifest.json',
  '/flutter.js',
  '/flutter_bootstrap.js',
  '/main.dart.js',
  '/canvaskit/canvaskit.js',
  '/canvaskit/canvaskit.wasm',
  '/favicon.png',
  '/icons/Icon-192.png',
  '/icons/Icon-512.png',
  '/assets/FontManifest.json',
  '/assets/AssetManifest.bin',
  '/assets/assets/images/bg_sky_meadow.jpg',
  '/assets/assets/images/mascot_capybara.png',
  '/assets/assets/images/memodex_logo.png',
  '/assets/google_fonts/PressStart2P-Regular.ttf',
  '/assets/google_fonts/Silkscreen-Regular.ttf',
  '/assets/google_fonts/Silkscreen-Bold.ttf',
  '/assets/google_fonts/PixelifySans-Regular.ttf',
  '/assets/google_fonts/PixelifySans-Medium.ttf',
  '/assets/google_fonts/PixelifySans-SemiBold.ttf',
  '/assets/google_fonts/PixelifySans-Bold.ttf',
];

const FONT_ORIGINS = [
  'https://fonts.googleapis.com',
  'https://fonts.gstatic.com',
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
  const isSameOrigin = url.origin === self.location.origin;
  const isGoogleFonts = FONT_ORIGINS.includes(url.origin);

  if (!isSameOrigin && !isGoogleFonts) return;

  // Never intercept the service worker script itself
  if (isSameOrigin && url.pathname === '/sw.js') return;

  // Cache Google Fonts CDN CSS & font binaries (cache-first with refresh)
  if (isGoogleFonts) {
    event.respondWith(
      caches.open(CACHE_NAME).then(async (cache) => {
        const cached = await cache.match(req);
        const networkPromise = fetch(req)
          .then((resp) => {
            if (resp && (resp.ok || resp.type === 'opaque')) {
              cache.put(req, resp.clone());
            }
            return resp;
          })
          .catch(() => cached);
        return cached || networkPromise;
      })
    );
    return;
  }

  // Page navigations (including iOS Home Screen launch at '/'):
  // Network-first to pick up deploys, instant fallback to cached '/' or '/index.html'.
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

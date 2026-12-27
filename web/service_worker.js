'use strict';

// Çetele - Tally Night çevrimdışı service worker (Paket 13).
// `flutter build web --release --web-content-hash --no-web-resources-cdn`
// çıktısındaki precache_manifest.json'daki tüm dosyaları (sqlite3.wasm,
// drift_worker.js, ikonlar, fontlar, canvaskit dahil) önbelleğe alır.
// giriş dosyaları (index.html, flutter_bootstrap.js, manifest) ağ-öncelikli,
// içerik-hash'li varlıklar önbellek-önceliklidir.

const CACHE_PREFIX = 'cetele-precache-';
let cacheNamePromise = null;
// Cache adı sürüm damgasından türetilir: yeni deploy = yeni cache,
// activate eski cache'leri siler (sabit v1 sorunu kapandı).
function cacheName() {
  if (!cacheNamePromise) {
    cacheNamePromise = (async () => {
      try {
        const r = await fetch('version.json', { cache: 'no-store' });
        if (r.ok) {
          const v = await r.json();
          const stamp = [v.version, v.build_number].filter(Boolean).join('+');
          if (stamp) return CACHE_PREFIX + stamp;
        }
      } catch (e) {}
      return CACHE_PREFIX + 'fallback';
    })();
  }
  return cacheNamePromise;
}
const MANIFEST_URL = 'precache_manifest.json';
const CORE = ['index.html', 'flutter_bootstrap.js', 'manifest.json', 'favicon.png'];
const NETWORK_FIRST = new Set([
  'index.html',
  'flutter_bootstrap.js',
  'precache_manifest.json',
  'manifest.json',
  'version.json',
]);

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(await cacheName());
    const urls = new Set(CORE);
    try {
      const response = await fetch(MANIFEST_URL, { cache: 'no-store' });
      if (response.ok) {
        const manifest = await response.json();
        for (const entry of manifest.entries || []) {
          if (entry && typeof entry.url === 'string') urls.add(entry.url);
        }
      }
    } catch (e) {
      // İlk kurulumda manifest alınamazsa çekirdek dosyalarla devam et.
    }
    await Promise.all(
      [...urls].map(async (url) => {
        try {
          const response = await fetch(url, { cache: 'no-store' });
          if (response.ok) await cache.put(url, response);
        } catch (e) {
          // Tek dosya alınamazsa diğerleri yine de önbelleğe girer.
        }
      })
    );
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(
      keys
        .filter((key) => key.startsWith(CACHE_PREFIX) && key !== (await cacheName()))
        .map((key) => caches.delete(key))
    );
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return; // Formspree vb. dokunulmaz
  const path = url.pathname.replace(/^\/+/, '');
  if (request.mode === 'navigate' || NETWORK_FIRST.has(path)) {
    event.respondWith(networkFirst(request));
  } else {
    event.respondWith(cacheFirst(request));
  }
});

async function networkFirst(request) {
  const cache = await caches.open(await cacheName());
  try {
    const response = await fetch(request);
    if (response && response.ok) {
      cache.put(request, response.clone());
    }
    return response;
  } catch (e) {
    const cached = await cache.match(request, { ignoreSearch: true });
    if (cached) return cached;
    if (request.mode === 'navigate') {
      const index = await cache.match('index.html');
      if (index) return index;
    }
    return Response.error();
  }
}

async function cacheFirst(request) {
  const cache = await caches.open(await cacheName());
  const cached = await cache.match(request);
  if (cached) return cached;
  try {
    const response = await fetch(request);
    if (response && response.ok) {
      cache.put(request, response.clone());
    }
    return response;
  } catch (e) {
    return Response.error();
  }
}

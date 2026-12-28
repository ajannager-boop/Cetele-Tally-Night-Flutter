'use strict';

// Çetele - Tally Night çevrimdışı service worker (Paket 13).
// `flutter build web --release --web-content-hash --no-web-resources-cdn`
// çıktısındaki precache_manifest.json'daki tüm dosyaları (sqlite3.wasm,
// drift_worker.js, ikonlar, fontlar, canvaskit dahil) önbelleğe alır.
// giriş dosyaları (index.html, flutter_bootstrap.js, manifest) ağ-öncelikli,
// içerik-hash'li varlıklar önbellek-önceliklidir.

const CACHE_PREFIX = 'cetele-precache-';
const MANIFEST_URL = 'precache_manifest.json';
let cacheNamePromise = null;
// Cache adı sürüm + precache manifest içeriğinin hash'inden türetilir.
// Yalnız sürüm kullanmak yetmez: sürüm artmadan yapılan deploy'larda
// (D5/D6/H1 hepsi 1.0.2+3) cache adı aynı kalıyor, hash'siz varlıklar
// (örn. assets/fonts/MaterialIcons-Regular.otf ikon fontu alt kümesi)
// eski cache'ten sunulup yeni ikonlar boş görünüyordu (madde 32).
function cacheName() {
  if (!cacheNamePromise) {
    cacheNamePromise = (async () => {
      let stamp = '';
      try {
        const r = await fetch('version.json', { cache: 'no-store' });
        if (r.ok) {
          const v = await r.json();
          stamp = [v.version, v.build_number].filter(Boolean).join('+');
        }
      } catch (e) {}
      try {
        const r = await fetch(MANIFEST_URL, { cache: 'no-store' });
        if (r.ok) {
          const text = await r.text();
          let hash = 5381;
          for (let i = 0; i < text.length; i++) {
            hash = ((hash << 5) + hash + text.charCodeAt(i)) >>> 0;
          }
          stamp = (stamp ? stamp + '-' : '') + hash.toString(36);
        }
      } catch (e) {}
      return CACHE_PREFIX + (stamp || 'fallback');
    })();
  }
  return cacheNamePromise;
}
const CORE = ['index.html', 'flutter_bootstrap.js', 'manifest.json', 'favicon.png'];
const NETWORK_FIRST = new Set([
  'index.html',
  'flutter_bootstrap.js',
  'main.dart.js',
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
          const type = response.headers.get('content-type') || '';
          if (response.ok && (url.endsWith('.html') || !type.includes('text/html'))) {
            await cache.put(url, response);
          }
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
    const current = await cacheName();
    await Promise.all(
      keys
        .filter((key) => key.startsWith(CACHE_PREFIX) && key !== current)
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
  // Firebase Auth işleyicisi (/__/auth/handler) SW'ye hiç uğramasın:
  // navigasyonu yakalayıp önbelleğe almak redirect giriş dönüşünü
  // sessizce bozabiliyordu.
  if (url.pathname.startsWith('/__/')) return;
  const path = url.pathname.replace(/^\/+/, '');
  if (request.mode === 'navigate' || NETWORK_FIRST.has(path) || path.startsWith('assets/fonts/')) {
    event.respondWith(networkFirst(request));
  } else {
    event.respondWith(cacheFirst(request));
  }
});

function cacheable(request, response) {
  if (!response || !response.ok) return false;
  // SPA rewrite, olmayan hash'li bundle için 200 + index.html döner;
  // bunu JS/WASM URL'si altında önbelleğe almak açılışı kalıcı bozar.
  const type = response.headers.get('content-type') || '';
  if (request.mode !== 'navigate' && type.includes('text/html')) return false;
  return true;
}

async function networkFirst(request) {
  const cache = await caches.open(await cacheName());
  try {
    const response = await fetch(request);
    if (cacheable(request, response)) {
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
    if (cacheable(request, response)) {
      cache.put(request, response.clone());
    }
    return response;
  } catch (e) {
    return Response.error();
  }
}

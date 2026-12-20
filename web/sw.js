// CodeCats service worker: makes repeat visits start almost instantly.
//
// Flutter's own flutter_service_worker.js is deprecated and unregister
// itself, so this small worker does the caching instead:
//   - page navigations: network first, cache as offline fallback;
//   - other same-origin GETs (main.dart.js, canvaskit, media): serve the
//     cached copy immediately and revalidate in the background with the
//     stored ETag, so an unchanged file costs only a tiny 304 response
//     and an update shows up on the next visit.
const CACHE = 'codecats-v1';
const ETAGS = 'codecats-etags-v1';

self.addEventListener('install', (e) => self.skipWaiting());
self.addEventListener('activate', (e) => {
  e.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys
        .filter((k) => k !== CACHE && k !== ETAGS)
        .map((k) => caches.delete(k)));
  })());
});

async function revalidate(request, cache, etags) {
  try {
    const cached = await cache.match(request);
    const etag = cached ? await etags.match(request) : null;
    const headers = new Headers();
    if (etag) {
      const tag = etag.headers.get('x-sw-etag');
      if (tag) headers.set('If-None-Match', tag);
    }
    const fresh = await fetch(request, {headers});
    if (fresh.status === 304 && cached) return;
    // The Cache API rejects partial (206) responses; pass them through.
    if (fresh.status === 200) {
      await cache.put(request, fresh.clone());
      const tag = fresh.headers.get('etag');
      if (tag) {
        await etags.put(request, new Response('', {
          headers: {'x-sw-etag': tag},
        }));
      }
    }
  } catch (_) {
    // Offline or flaky network: keep serving the cached copy.
  }
}

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== self.location.origin) {
    return;
  }
  if (e.request.mode === 'navigate') {
    e.respondWith((async () => {
      const cache = await caches.open(CACHE);
      try {
        const fresh = await fetch(e.request);
        if (fresh.status === 200) await cache.put(e.request, fresh.clone());
        return fresh;
      } catch (_) {
        const cached = await cache.match(e.request);
        if (cached) return cached;
        return Response.error();
      }
    })());
    return;
  }
  e.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const cached = await cache.match(e.request);
    if (cached) {
      e.waitUntil(revalidate(e.request, cache, await caches.open(ETAGS)));
      return cached;
    }
    try {
      const fresh = await fetch(e.request);
      if (fresh.status === 200) await cache.put(e.request, fresh.clone());
      return fresh;
    } catch (_) {
      return Response.error();
    }
  })());
});

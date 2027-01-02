// Offline cache. VERSION and FILES are filled in by tool/finish-web.mjs: every
// release gets its own cache, which takes over once the old pages are closed or
// when pwa.js says that the app is idle.
const VERSION = 'dev';
const FILES = [];

const CACHE = `baby-melodies-${VERSION}`;

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    await cache.addAll(FILES.map((file) => new Request(file, { cache: 'reload' })));
    await addRenderer(cache);
  })());
});

// The renderer is not in FILES: get the new copy of the files this browser was
// using, or the first start after an update would not work offline.
async function addRenderer(cache) {
  for (const name of await caches.keys()) {
    if (!name.startsWith('baby-melodies-') || name === CACHE) continue;
    for (const { url } of await (await caches.open(name)).keys()) {
      if (!url.includes('/canvaskit/')) continue;
      // A file that no longer exists is not needed by this version.
      await cache.add(new Request(url, { cache: 'reload' })).catch(() => {});
    }
  }
}

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith('baby-melodies-') && name !== CACHE) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('message', (event) => {
  event.waitUntil((async () => {
    if (event.data === 'activate') {
      // Another open page may be playing with the old files.
      const pages = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
      if (pages.length === 1) await self.skipWaiting();
      return;
    }
    const cache = await caches.open(CACHE);
    for (const url of event.data) {
      if (new URL(url).origin === location.origin && !(await cache.match(url))) await cache.add(url);
    }
  })());
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method === 'GET' && new URL(request.url).origin === location.origin) {
    event.respondWith(respond(request));
  }
});

async function respond(request) {
  const cache = await caches.open(CACHE);
  const cached = await cache.match(request.url, { ignoreSearch: true });
  if (!cached) {
    const response = await fetch(request);
    if (response.status === 200 && request.url.includes('/canvaskit/')) {
      await cache.put(request.url, response.clone());
    }
    return response;
  }

  const range = /^bytes=(\d+)-(\d*)$/.exec(request.headers.get('range') ?? '');
  return range ? slice(cached, Number(range[1]), range[2]) : cached;
}

// Safari plays audio only from servers that answer byte-range requests.
async function slice(response, start, lastByte) {
  const blob = await response.blob();
  const end = Math.min(lastByte ? Number(lastByte) : Infinity, blob.size - 1);
  if (start > end) {
    return new Response(null, { status: 416, headers: { 'Content-Range': `bytes */${blob.size}` } });
  }
  return new Response(blob.slice(start, end + 1), {
    status: 206,
    headers: {
      'Accept-Ranges': 'bytes',
      'Content-Type': response.headers.get('Content-Type') ?? 'audio/mpeg',
      'Content-Range': `bytes ${start}-${end}/${blob.size}`,
      'Content-Length': String(end - start + 1),
    },
  });
}

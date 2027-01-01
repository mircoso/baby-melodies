// Offline cache. VERSION and FILES are filled in by tool/finish-web.mjs: every
// release gets its own cache, which takes over once the old pages are closed.
const VERSION = 'dev';
const FILES = [];

const CACHE = `baby-melodies-${VERSION}`;

self.addEventListener('install', (event) => {
  event.waitUntil(caches.open(CACHE).then((cache) =>
    cache.addAll(FILES.map((file) => new Request(file, { cache: 'reload' })))));
});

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

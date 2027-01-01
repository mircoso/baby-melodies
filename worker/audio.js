// Runs only for the melodies (run_worker_first in wrangler.jsonc). Static assets
// ignore byte ranges, but Safari plays audio only from servers that honour them.
export default {
  async fetch(request, env) {
    const range = /^bytes=(\d+)-(\d*)$/.exec(request.headers.get('range') ?? '');
    const headers = new Headers(request.headers);
    headers.delete('range');
    const response = await env.ASSETS.fetch(new Request(request, { headers }));
    if (response.status !== 200 || request.method !== 'GET') return response;

    const result = new Headers(response.headers);
    result.set('Accept-Ranges', 'bytes');
    if (!range) return new Response(response.body, { headers: result });

    const bytes = await response.arrayBuffer();
    const size = bytes.byteLength;
    const start = Number(range[1]);
    const end = Math.min(range[2] ? Number(range[2]) : Infinity, size - 1);
    if (start > end) {
      return new Response(null, { status: 416, headers: { 'Content-Range': `bytes */${size}` } });
    }
    result.set('Content-Range', `bytes ${start}-${end}/${size}`);
    result.set('Content-Length', String(end - start + 1));
    return new Response(bytes.slice(start, end + 1), { status: 206, headers: result });
  },
};

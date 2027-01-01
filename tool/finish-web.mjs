// Runs after `flutter build web`: adds the licence, switches the ads on or off
// (ads.json) and fills in the list of files that web/sw.js keeps for offline use.
import { createHash } from 'node:crypto';
import { copyFileSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join, relative } from 'node:path';

const root = 'build/web';
copyFileSync('LICENSE', join(root, 'LICENSE.txt'));
copyFileSync('NOTICE.md', join(root, 'NOTICE.txt'));
// Copied again, so the ads can be switched without rebuilding the app.
for (const file of ['ads.js', 'pwa.js', 'style.css']) copyFileSync(join('web', file), join(root, file));

// With the ads off the site has no trace of ads and keeps its strict policy.
const ads = JSON.parse(readFileSync('ads.json', 'utf8'));
const dropped = ads.enabled ? 'no-ads' : 'ads';
const section = new RegExp(` *<!-- ${dropped} -->[\\s\\S]*?<!-- /${dropped} -->\\r?\\n`, 'g');
for (const page of ['index.html', 'privacy.html']) {
  const html = readFileSync(join('web', page), 'utf8')
    .replace(section, '')
    .replace(/ *<!-- \/?(no-)?ads -->\r?\n/g, '')
    .replace(/\{\{(\w+)\}\}/g, (_, key) => ads[key])
    .replace('$FLUTTER_BASE_HREF', '/');
  writeFileSync(join(root, page), html);
}
if (ads.enabled) {
  // Google does not publish a stable list of the servers AdSense uses, so any
  // HTTPS one must be allowed. media-src and autoplay keep the ads silent.
  const policy = "default-src 'none'; script-src 'self' 'unsafe-inline' 'unsafe-eval' 'wasm-unsafe-eval' https:; style-src 'self' 'unsafe-inline' https:; img-src 'self' https: blob: data:; font-src 'self' https: data:; media-src 'self'; connect-src 'self' https:; frame-src https:; worker-src 'self'; manifest-src 'self'; base-uri 'self'; form-action 'none'; frame-ancestors 'none'";
  const headers = readFileSync('web/_headers', 'utf8')
    .replace(/(Content-Security-Policy: ).*/, `$1${policy}`)
    .replace(/(Referrer-Policy: ).*/, '$1strict-origin-when-cross-origin')
    .replace(/(Cross-Origin-Opener-Policy: ).*/, '$1same-origin-allow-popups');
  writeFileSync(join(root, '_headers'), headers);
} else {
  copyFileSync('web/_headers', join(root, '_headers'));
  rmSync(join(root, 'ads.js'), { force: true });
}

// Flutter's own worker would fight with ours.
rmSync(join(root, 'flutter_service_worker.js'), { force: true });

// canvaskit/ is cached on demand: each browser needs only one of its variants.
// privacy.html is served at /privacy, and a cached redirect cannot be opened.
const skipped = /^(canvaskit\/|sw\.js$|_headers$|privacy\.html$|LICENSE\.txt$|NOTICE\.txt$|\.)|\.map$/;

const files = readdirSync(root, { recursive: true, withFileTypes: true })
  .filter((entry) => entry.isFile())
  .map((entry) => relative(root, join(entry.parentPath, entry.name)).replaceAll('\\', '/'))
  .filter((file) => !skipped.test(file))
  .sort();

const hash = createHash('sha256');
for (const file of files) hash.update(file).update(readFileSync(join(root, file)));
const version = hash.digest('hex').slice(0, 12);

const urls = files.map((file) => (file === 'index.html' ? './' : file));
const worker = readFileSync('web/sw.js', 'utf8')
  .replace("const VERSION = 'dev';", `const VERSION = '${version}';`)
  .replace('const FILES = [];', `const FILES = ${JSON.stringify(urls)};`);
if (!worker.includes(version) || worker.includes('const FILES = [];')) {
  throw new Error('web/sw.js no longer has the expected placeholders');
}
writeFileSync(join(root, 'sw.js'), worker);
console.log(`Offline cache ${version}: ${urls.length} files, ads ${ads.enabled ? 'on' : 'off'}`);

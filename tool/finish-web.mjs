// Runs after `flutter build web`: adds the licence and fills in the list of files
// that web/sw.js keeps for offline use.
import { createHash } from 'node:crypto';
import { copyFileSync, cpSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { languages, writePages } from './pages.mjs';

const root = 'build/web';
copyFileSync('LICENSE', join(root, 'LICENSE.txt'));
copyFileSync('NOTICE.md', join(root, 'NOTICE.txt'));
// Copied again, so the pages can change without rebuilding the app.
// flutter_bootstrap.js is a template: only the build can fill it in.
cpSync('web', root, { recursive: true, filter: (file) => !file.endsWith('flutter_bootstrap.js') });
const index = readFileSync('web/index.html', 'utf8').replace('$FLUTTER_BASE_HREF', '/');
writeFileSync(join(root, 'index.html'), index);
writePages(root);

// Flutter's own worker would fight with ours.
rmSync(join(root, 'flutter_service_worker.js'), { force: true });

// canvaskit/ is cached on demand: each browser needs only one of its variants.
// privacy.html is served at /privacy, and a cached redirect cannot be opened.
// The rest is for search engines, including their ownership checks.
const skipped = new RegExp(
  `^(canvaskit/|(${languages.join('|')})/|sw\\.js$|_headers$|privacy\\.html$|LICENSE\\.txt$|NOTICE\\.txt$|\\.` +
  '|robots\\.txt$|sitemap\\.xml$|icons/og\\.png$|google\\w+\\.html$|BingSiteAuth\\.xml$|[0-9a-f]{32}\\.txt$)|\\.map$',
);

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
console.log(`Offline cache ${version}: ${urls.length} files`);

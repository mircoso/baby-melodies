{{flutter_js}}
{{flutter_build_config}}

// No serviceWorkerSettings: offline support is in sw.js, registered by pwa.js.
window.addEventListener('flutter-first-frame', () => document.getElementById('loading')?.remove());
_flutter.loader.load({
  config: { hostElement: document.getElementById('app') },
});

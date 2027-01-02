// Registers the offline cache. Development servers never get a service worker.
if ('serviceWorker' in navigator && location.hostname !== 'localhost') {
  const { serviceWorker } = navigator;
  let registration;
  let stopped = true;
  let controlled = Boolean(serviceWorker.controller);
  let outdated = false;

  // Moves to a downloaded version only while nobody is looking or listening:
  // first the new worker takes over, then the page loads again from its cache.
  const update = () => {
    if (!stopped || !document.hidden) return;
    if (outdated) location.reload();
    else registration?.waiting?.postMessage('activate');
  };

  // Sent by lib/services/background_update_web.dart.
  window.addEventListener('playback', (event) => {
    stopped = event.detail === 'stopped';
    update();
  });
  // An installed app can stay open for days: look for news when it comes back.
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) update();
    else registration?.update().catch(() => {});
  });
  serviceWorker.addEventListener('controllerchange', () => {
    // On the first visit the worker takes control of a page that is already new.
    outdated ||= controlled;
    controlled = true;
    update();
  });

  window.addEventListener('load', async () => {
    try {
      registration = await serviceWorker.register('sw.js');
      const watch = (worker) => worker?.addEventListener('statechange', update);
      watch(registration.installing);
      registration.addEventListener('updatefound', () => watch(registration.installing));
      const { active } = await serviceWorker.ready;
      // Each browser loads its own renderer, before the worker is in control on
      // the first visit: tell the worker which files were used so they are kept.
      new PerformanceObserver((list) => {
        const used = list.getEntries().map((entry) => entry.name)
          .filter((url) => url.startsWith(`${location.origin}/canvaskit/`));
        if (used.length) active.postMessage(used);
      }).observe({ type: 'resource', buffered: true });
    } catch (error) {
      console.warn('Offline mode not available', error);
    }
  });
}

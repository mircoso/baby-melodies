// Registers the offline cache. Development servers never get a service worker.
if ('serviceWorker' in navigator && location.hostname !== 'localhost') {
  window.addEventListener('load', async () => {
    try {
      await navigator.serviceWorker.register('sw.js');
      const { active } = await navigator.serviceWorker.ready;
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

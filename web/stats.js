// Anonymous visit counter (GoatCounter): which page was opened, nothing else.
// No cookies and no personal data. It runs on the official site only.
if (location.hostname === 'babymelodies.mircoso.com') {
  const installed = matchMedia('(display-mode: standalone)').matches || navigator.standalone === true;
  const query = new URLSearchParams({
    p: installed ? '/installed-app' : location.pathname,
    t: installed ? 'Installed app' : document.title,
    s: `${screen.width},${screen.height},${devicePixelRatio || 1}`,
    rnd: Math.random().toString(36).slice(2, 7),
  });
  if (document.referrer) query.set('r', document.referrer);
  new Image().src = `https://babymelodies.goatcounter.com/count?${query}`;
}

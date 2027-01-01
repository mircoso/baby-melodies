// The AdSense banner below the app. tool/finish-web.mjs includes this file only
// when ads.json enables the ads. Ads never make sound by themselves: the headers
// it writes forbid media in this page and autoplay with sound in the ad frames.
const box = document.getElementById('ad');
// Forks and previews must not send traffic to this account.
if (location.hostname === box.dataset.host) {
  // Google allows only these words as a heading for the ads.
  const texts = {
    it: ['Annunci', 'Scelte sulla privacy'],
    fr: ['Annonces', 'Choix de confidentialité'],
    es: ['Anuncios', 'Opciones de privacidad'],
    de: ['Anzeigen', 'Datenschutzoptionen'],
    pt: ['Anúncios', 'Opções de privacidade'],
  };
  // The language picked in the app comes first.
  let picked = '';
  try { picked = JSON.parse(localStorage.getItem('flutter.language')) ?? ''; } catch {}
  const language = [picked, ...navigator.languages].map((l) => l.slice(0, 2)).find((l) => l === 'en' || texts[l]);
  const [label, choices] = texts[language] ?? ['Advertisements', 'Privacy choices'];
  box.querySelector('span').textContent = label;
  box.querySelector('button').textContent = choices;

  const ads = (window.adsbygoogle = window.adsbygoogle || []);
  // The app is about babies: no profiling, whatever the consent.
  ads.requestNonPersonalizedAds = 1;

  // Google's consent message (AdSense > Privacy & messaging) comes with the same
  // script. Where it applies, this button lets people change their choice.
  const fc = (window.googlefc = window.googlefc || {});
  fc.callbackQueue = fc.callbackQueue || [];
  const choice = box.querySelector('button');
  fc.callbackQueue.push({ CONSENT_API_READY: () => (choice.hidden = false) });
  choice.addEventListener('click', () => fc.callbackQueue.push(fc.showRevocationMessage));

  const script = document.createElement('script');
  script.async = true;
  script.crossOrigin = 'anonymous';
  script.src = `https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=${box.querySelector('ins').dataset.adClient}`;
  // Offline or blocked: the app keeps the whole page.
  script.onerror = () => (box.hidden = true);
  // Visible before the request: AdSense refuses a box without a width.
  box.hidden = false;
  ads.push({});
  document.head.append(script);
}

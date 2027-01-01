// The AdSense banner below the app. tool/finish-web.mjs includes this file only
// when ads.json has an ad unit. Ads never make sound by themselves: the headers
// it writes forbid media in this page and autoplay with sound in the ad frames.
const box = document.getElementById('ad');
// Forks and previews must not send traffic to this account.
if (location.hostname === box.dataset.host) {
  const ads = (window.adsbygoogle = window.adsbygoogle || []);
  // The app is about babies: no profiling, whatever the consent.
  ads.requestNonPersonalizedAds = 1;
  const script = document.createElement('script');
  script.async = true;
  script.crossOrigin = 'anonymous';
  script.src = `https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=${box.querySelector('ins').dataset.adClient}`;
  // Offline or blocked: the app keeps the whole page.
  script.onload = () => {
    box.hidden = false;
    ads.push({});
  };
  document.head.append(script);
}

// The presentation page of each language (/it/, /en/, ...) and the sitemap.
// Search engines read these: the app itself is drawn by Flutter and has no text.
import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const site = 'https://babymelodies.mircoso.com';

const pages = {
  it: {
    name: 'Italiano',
    title: 'Ninne nanne e rumori bianchi gratis – Baby Melodies',
    description: 'Ninne nanne e suoni della natura per far addormentare i bambini, con timer di spegnimento da 1 a 3 ore. Gratis, senza pubblicità e senza registrazione.',
    heading: 'Ninne nanne e rumori bianchi per dormire',
    intro: 'Baby Melodies riproduce ninne nanne o suoni della natura in modo continuo e casuale, e si ferma da sola dopo il tempo che scegli. È gratuita, open source, senza pubblicità e senza registrazione.',
    open: 'Apri Baby Melodies',
    listen: 'Cosa puoi ascoltare',
    music: 'Ninne nanne al carillon',
    tunes: 'Ninna nanna di Brahms, Brilla brilla la stellina, Fra Martino campanaro, Au clair de la lune, Inno alla gioia, Canone di Pachelbel, Per Elisa.',
    noise: 'Rumori bianchi e suoni della natura',
    noises: 'pioggia, onde del mare, vento, ruscello, pioggia sul tetto, foglie e il suono del grembo. Se vuoi, puoi aggiungere la cascata e i grilli.',
    how: 'Come funziona',
    steps: [
      'Scegli musica o rumori bianchi, poi la durata: 1, 2 o 3 ore.',
      'Premi Play: i brani si alternano senza interruzioni fino allo scadere del tempo.',
      'Puoi installarla sul telefono come un’app. Dopo la prima visita funziona anche senza connessione.',
    ],
    advice: 'Tieni il volume basso e il dispositivo lontano dalla culla.',
    source: 'Codice sorgente',
  },
  en: {
    name: 'English',
    title: 'Free lullabies and white noise – Baby Melodies',
    description: 'Lullabies and nature sounds to help babies fall asleep, with a sleep timer from 1 to 3 hours. Free, with no ads and no sign-up.',
    heading: 'Lullabies and white noise for sleep',
    intro: 'Baby Melodies plays lullabies or nature sounds non-stop in random order, and stops by itself after the time you choose. It is free and open source, with no ads and no sign-up.',
    open: 'Open Baby Melodies',
    listen: 'What you can listen to',
    music: 'Music box lullabies',
    tunes: 'Brahms’ Lullaby, Twinkle, Twinkle, Little Star, Frère Jacques, Au clair de la lune, Ode to Joy, Pachelbel’s Canon, Für Elise.',
    noise: 'White noise and nature sounds',
    noises: 'rain, ocean waves, wind, a stream, rain on the roof, rustling leaves and the sound of the womb. You can also add a waterfall and crickets.',
    how: 'How it works',
    steps: [
      'Choose music or white noise, then the duration: 1, 2 or 3 hours.',
      'Press Play: the tracks follow one another without a break until the time is up.',
      'You can install it on your phone like an app. After the first visit it also works offline.',
    ],
    advice: 'Keep the volume low and the device away from the crib.',
    source: 'Source code',
  },
  fr: {
    name: 'Français',
    title: 'Berceuses et bruits blancs gratuits – Baby Melodies',
    description: 'Berceuses et sons de la nature pour endormir les bébés, avec une minuterie de 1 à 3 heures. Gratuit, sans publicité et sans inscription.',
    heading: 'Berceuses et bruits blancs pour dormir',
    intro: 'Baby Melodies joue des berceuses ou des sons de la nature en continu et dans un ordre aléatoire, puis s’arrête toute seule au bout du temps choisi. Elle est gratuite et open source, sans publicité et sans inscription.',
    open: 'Ouvrir Baby Melodies',
    listen: 'Ce que vous pouvez écouter',
    music: 'Berceuses de boîte à musique',
    tunes: 'Berceuse de Brahms, Ah ! vous dirai-je, maman, Frère Jacques, Au clair de la lune, Hymne à la joie, Canon de Pachelbel, La Lettre à Élise.',
    noise: 'Bruits blancs et sons de la nature',
    noises: 'pluie, vagues, vent, ruisseau, pluie sur le toit, feuilles et le son du ventre maternel. Vous pouvez aussi ajouter la cascade et les grillons.',
    how: 'Comment ça marche',
    steps: [
      'Choisissez la musique ou les bruits blancs, puis la durée : 1, 2 ou 3 heures.',
      'Appuyez sur Play : les morceaux s’enchaînent sans interruption jusqu’à la fin du temps choisi.',
      'Vous pouvez l’installer sur votre téléphone comme une application. Après la première visite, elle fonctionne aussi hors connexion.',
    ],
    advice: 'Gardez le volume bas et l’appareil loin du berceau.',
    source: 'Code source',
  },
  es: {
    name: 'Español',
    title: 'Nanas y ruido blanco gratis – Baby Melodies',
    description: 'Nanas y sonidos de la naturaleza para dormir a los bebés, con temporizador de 1 a 3 horas. Gratis, sin publicidad y sin registro.',
    heading: 'Nanas y ruido blanco para dormir',
    intro: 'Baby Melodies reproduce nanas o sonidos de la naturaleza de forma continua y aleatoria, y se detiene sola cuando pasa el tiempo que elijas. Es gratuita y de código abierto, sin publicidad y sin registro.',
    open: 'Abrir Baby Melodies',
    listen: 'Qué puedes escuchar',
    music: 'Nanas de caja de música',
    tunes: 'Canción de cuna de Brahms, Estrellita, ¿dónde estás?, Martinillo, Au clair de la lune, Himno a la alegría, Canon de Pachelbel, Para Elisa.',
    noise: 'Ruido blanco y sonidos de la naturaleza',
    noises: 'lluvia, olas del mar, viento, arroyo, lluvia en el tejado, hojas y el sonido del vientre materno. También puedes añadir la cascada y los grillos.',
    how: 'Cómo funciona',
    steps: [
      'Elige música o ruido blanco y luego la duración: 1, 2 o 3 horas.',
      'Pulsa Play: las pistas se suceden sin interrupciones hasta que se acaba el tiempo.',
      'Puedes instalarla en el teléfono como una aplicación. Después de la primera visita también funciona sin conexión.',
    ],
    advice: 'Mantén el volumen bajo y el dispositivo lejos de la cuna.',
    source: 'Código fuente',
  },
  de: {
    name: 'Deutsch',
    title: 'Schlaflieder und weißes Rauschen gratis – Baby Melodies',
    description: 'Schlaflieder und Naturgeräusche zum Einschlafen für Babys, mit Timer von 1 bis 3 Stunden. Kostenlos, ohne Werbung und ohne Anmeldung.',
    heading: 'Schlaflieder und weißes Rauschen zum Einschlafen',
    intro: 'Baby Melodies spielt Schlaflieder oder Naturgeräusche ohne Pause in zufälliger Reihenfolge und stoppt nach der gewählten Zeit von selbst. Die App ist kostenlos und Open Source, ohne Werbung und ohne Anmeldung.',
    open: 'Baby Melodies öffnen',
    listen: 'Was Sie hören können',
    music: 'Schlaflieder als Spieluhr',
    tunes: 'Wiegenlied von Brahms, Funkel, funkel, kleiner Stern, Bruder Jakob, Au clair de la lune, An die Freude, Kanon von Pachelbel, Für Elise.',
    noise: 'Weißes Rauschen und Naturgeräusche',
    noises: 'Regen, Meereswellen, Wind, Bach, Regen auf dem Dach, Blätterrauschen und Geräusche aus dem Mutterleib. Auf Wunsch kommen Wasserfall und Grillen dazu.',
    how: 'So funktioniert es',
    steps: [
      'Wählen Sie Musik oder weißes Rauschen und dann die Dauer: 1, 2 oder 3 Stunden.',
      'Drücken Sie auf Play: Die Stücke laufen ohne Unterbrechung, bis die Zeit abgelaufen ist.',
      'Sie können Baby Melodies wie eine App auf dem Handy installieren. Nach dem ersten Besuch funktioniert es auch offline.',
    ],
    advice: 'Halten Sie die Lautstärke niedrig und das Gerät vom Kinderbett fern.',
    source: 'Quellcode',
  },
  pt: {
    name: 'Português',
    title: 'Canções de embalar e ruído branco grátis – Baby Melodies',
    description: 'Canções de embalar e sons da natureza para adormecer os bebés, com temporizador de 1 a 3 horas. Grátis, sem publicidade e sem registo.',
    heading: 'Canções de embalar e ruído branco para dormir',
    intro: 'Baby Melodies reproduz canções de embalar ou sons da natureza de forma contínua e aleatória, e para sozinha ao fim do tempo que escolher. É gratuita e de código aberto, sem publicidade e sem registo.',
    open: 'Abrir Baby Melodies',
    listen: 'O que pode ouvir',
    music: 'Canções de embalar em caixa de música',
    tunes: 'Canção de embalar de Brahms, Brilha, brilha, estrelinha, Frei João, Au clair de la lune, Hino à alegria, Cânone de Pachelbel, Para Elisa.',
    noise: 'Ruído branco e sons da natureza',
    noises: 'chuva, ondas do mar, vento, riacho, chuva no telhado, folhas e o som do ventre materno. Também pode acrescentar a cascata e os grilos.',
    how: 'Como funciona',
    steps: [
      'Escolha música ou ruído branco e depois a duração: 1, 2 ou 3 horas.',
      'Prima Play: as faixas sucedem-se sem interrupções até o tempo terminar.',
      'Pode instalá-la no telemóvel como uma aplicação. Depois da primeira visita também funciona sem ligação.',
    ],
    advice: 'Mantenha o volume baixo e o dispositivo longe do berço.',
    source: 'Código-fonte',
  },
};

export const languages = Object.keys(pages);

const alternates = [...languages.map((code) => [code, `${site}/${code}/`]), ['x-default', `${site}/`]];

const html = (code, page) => `<!DOCTYPE html>
<html lang="${code}">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${page.title}</title>
  <meta name="description" content="${page.description}">
  <link rel="canonical" href="${site}/${code}/">
${alternates.map(([lang, url]) => `  <link rel="alternate" hreflang="${lang}" href="${url}">`).join('\n')}
  <meta property="og:type" content="website">
  <meta property="og:title" content="${page.title}">
  <meta property="og:description" content="${page.description}">
  <meta property="og:url" content="${site}/${code}/">
  <meta property="og:image" content="${site}/icons/og.png">
  <link rel="icon" type="image/png" href="/favicon.png">
  <link rel="stylesheet" href="/style.css">
  <script src="/stats.js" defer></script>
</head>
<body>
<main>
  <nav>${languages.map((other) => (other === code
    ? `<b>${page.name}</b>`
    : `<a href="/${other}/" lang="${other}" hreflang="${other}">${pages[other].name}</a>`)).join(' · ')}</nav>

  <section>
    <img class="logo" src="/icons/Icon-192.png" alt="" width="96" height="96">
    <h1>${page.heading}</h1>
    <p>${page.intro}</p>
    <a class="open" href="/">${page.open}</a>
  </section>

  <section>
    <h2>${page.listen}</h2>
    <p><b>${page.music}</b>: ${page.tunes}</p>
    <p><b>${page.noise}</b>: ${page.noises}</p>
  </section>

  <section>
    <h2>${page.how}</h2>
    <ol>
${page.steps.map((step) => `      <li>${step}</li>`).join('\n')}
    </ol>
    <p>${page.advice}</p>
  </section>

  <footer><a href="/privacy#${code}">Privacy</a> · <a href="https://github.com/mircoso/baby-melodies">${page.source}</a> · <a href="https://mircoso.com/">mircoso.com</a></footer>
</main>
</body>
</html>
`;

export function writePages(root) {
  for (const [code, page] of Object.entries(pages)) {
    mkdirSync(join(root, code), { recursive: true });
    writeFileSync(join(root, code, 'index.html'), html(code, page));
  }

  const today = new Date().toISOString().slice(0, 10);
  const links = alternates
    .map(([lang, url]) => `\n    <xhtml:link rel="alternate" hreflang="${lang}" href="${url}"/>`).join('');
  const entry = (url, extra = '') => `  <url>\n    <loc>${url}</loc>\n    <lastmod>${today}</lastmod>${extra}\n  </url>\n`;
  writeFileSync(join(root, 'sitemap.xml'), `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
${entry(`${site}/`, links)}${languages.map((code) => entry(`${site}/${code}/`, links)).join('')}${entry(`${site}/privacy`)}</urlset>
`);
  writeFileSync(join(root, 'robots.txt'), `User-agent: *\nAllow: /\n\nSitemap: ${site}/sitemap.xml\n`);
}

# Baby Melodies

Ninne nanne o rumori bianchi in riproduzione continua e casuale, con timer di spegnimento a 1, 2 o 3 ore. Gratis e open source, senza registrazione.

**App web: <https://babymelodies.mircoso.com>**

Si installa come un'app: su Android con *Installa app* nel menu di Chrome, su iPhone e iPad con *Condividi > Aggiungi alla schermata Home* in Safari. Dopo la prima visita funziona anche senza connessione.

*A free lullaby and white noise player with a sleep timer, written in Flutter for web, Android and iOS. Available in English, Italian, French, Spanish, German and Portuguese.*

## Sviluppo

Servono [Flutter](https://docs.flutter.dev/get-started/install) 3.47 o successivo e, per la pubblicazione, Node.js 22 o successivo.

```bash
flutter run -d chrome
```

```bash
flutter test
```

| Percorso | Contenuto |
| --- | --- |
| `lib/` | L'app: controller, servizi audio, interfaccia |
| `web/` | Pagina, manifest, service worker per l'uso offline, intestazioni di sicurezza |
| `lib/l10n/` | Le traduzioni (`app_*.arb`) |
| `assets/audio/` | Le melodie, generate da `tool/audio/build.mjs` |
| `assets/noise/` | I rumori per dormire, generati da `tool/audio/noise.mjs` |
| `android/`, `ios/` | Progetti nativi |

Per rigenerare melodie e rumori:

```bash
cd tool/audio && npm install && npm run build
```

## Pubblicazione su Cloudflare

Il sito è fatto di file statici su Cloudflare Workers; `worker/audio.js` aggiunge solo le richieste parziali dell'audio, necessarie a Safari. Chi pubblica una propria copia deve cambiare il dominio in `wrangler.jsonc` e gli indirizzi in `lib/app_info.dart`.

```bash
npm install
```

```bash
npx wrangler login
```

```bash
npm run build && npm run deploy
```

`ads.json` contiene l'account e l'unità pubblicitaria AdSense. Chi pubblica una propria copia deve metterci i propri dati o lasciare gli annunci spenti. Per accenderli, in quest'ordine:

1. Attendi che AdSense approvi il dominio principale: il suo `ads.txt` vale anche per i sottodomini.
2. Pubblica il messaggio di consenso GDPR in **Privacy e messaggi**.
3. Lascia spenti gli **annunci automatici**: potrebbero coprire l'app.
4. Metti `"enabled": true`, poi esegui `npm run build` e `npm run deploy`. Pagina privacy e intestazioni di sicurezza cambiano da sole.

`web/_headers` imposta una Content-Security-Policy che blocca ogni risorsa esterna: nessun font, script o contatore viene caricato da altri siti. Con gli annunci attivi la policy si apre ai server di Google, ma continua a vietare audio e video pubblicitari nella pagina e la riproduzione automatica con suono nei riquadri.

## Sostieni il progetto

[♥ Dona con PayPal](https://paypal.me/MircoSolato)

## Licenza

Copyright © 2027 [Mirco Solato](https://mircoso.com/)

- **Codice**: [GNU AGPL v3](LICENSE) o successiva. Puoi usarlo, studiarlo, modificarlo e ridistribuirlo; se ne pubblichi una versione modificata, anche solo come sito, devi offrirne i sorgenti con la stessa licenza.
- **Registrazioni musicali**: [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Le composizioni sono di pubblico dominio.
- **Nome e logo**: esclusi dalle licenze, vedi [NOTICE.md](NOTICE.md).

Per segnalare un problema di sicurezza usa *Security > Report a vulnerability* su GitHub, non una issue pubblica.

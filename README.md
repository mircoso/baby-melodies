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

Il sito è fatto di file statici su Cloudflare Workers; `worker/audio.js` aggiunge solo le richieste parziali dell'audio, necessarie a Safari. Chi pubblica una propria copia deve cambiare il dominio in `wrangler.jsonc`, `web/index.html`, `web/privacy.html` e `tool/pages.mjs`, e gli indirizzi in `lib/app_info.dart`.

```bash
npm install
```

```bash
npx wrangler login
```

```bash
npm run build && npm run deploy
```

Chi ha l'app aperta riceve la nuova versione da sola: viene scaricata in background ed entra in uso quando l'app non è in primo piano e la riproduzione è ferma, oppure alla riapertura.

L'app è pensata per i bambini piccoli: non contiene pubblicità.

`web/_headers` imposta una Content-Security-Policy che blocca ogni risorsa esterna: nessun font o script viene caricato da altri siti. L'unica eccezione è il contatore delle visite.

Il sito ufficiale conta le visite in forma anonima con [GoatCounter](https://www.goatcounter.com) (`web/stats.js`): niente cookie, niente dati personali. Le copie pubblicate altrove non lo contattano.

Le pagine di presentazione nelle sei lingue e la mappa del sito nascono da `tool/pages.mjs`. In `web/` ci sono anche i file con cui Google, Bing e IndexNow riconoscono il proprietario del sito ufficiale: chi pubblica una propria copia deve toglierli.

## Sostieni il progetto

[♥ Dona su Ko-fi](https://ko-fi.com/mircoso)

## Licenza

Copyright © 2027 [Mirco Solato](https://mircoso.com/)

- **Codice**: [GNU AGPL v3](LICENSE) o successiva. Puoi usarlo, studiarlo, modificarlo e ridistribuirlo; se ne pubblichi una versione modificata, anche solo come sito, devi offrirne i sorgenti con la stessa licenza.
- **Registrazioni musicali**: [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Le composizioni sono di pubblico dominio.
- **Nome e logo**: esclusi dalle licenze, vedi [NOTICE.md](NOTICE.md).

Per segnalare un problema di sicurezza usa *Security > Report a vulnerability* su GitHub, non una issue pubblica.

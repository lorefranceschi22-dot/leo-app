# LEO · Grow. Learn. Care.

Compagno digitale per i genitori nei primi 24 mesi del bambino.

**Versione 0.1 (MVP)**: profilo del bambino (anche più bambini), diario rapido
(allattamento con timer, biberon, sonno, pannolini, temperatura, note),
crescita con le curve OMS 0-24 mesi, Home riassuntiva, PDF per il pediatra e
backup cifrato con password.

## Privacy

I dati restano **solo sul dispositivo** (nel browser o nel telefono): non
esiste un server e niente viene inviato. Il backup è un file cifrato
(AES-256-GCM, chiave da password con PBKDF2) che si apre solo con la password
scelta dal genitore.

## Avvertenza

LEO è un supporto organizzativo e informativo: non fa diagnosi e non
sostituisce il pediatra. I percentili sono calcolati sugli standard di
crescita OMS (2006) e vanno interpretati da un professionista.

## Sviluppo

- Flutter (web, Android, iOS), database locale Drift/SQLite.
- `flutter test` esegue i test; `tool/avvia_web.bat` avvia la versione web
  in locale su <http://localhost:8080>.
- Le tabelle OMS si rigenerano con `python tool/genera_oms.py <cartella>`
  dai file del pacchetto ufficiale OMS "anthro".

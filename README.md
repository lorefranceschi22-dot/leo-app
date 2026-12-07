# LEO · Grow. Learn. Care.

Compagno digitale per i genitori nei primi 24 mesi del bambino.

**Versione 0.1 (MVP)**: profilo del bambino (anche più bambini), diario rapido
(allattamento con timer, biberon, sonno, pannolini, temperatura, note),
crescita con le curve OMS 0-24 mesi, calendario vaccinale (Lombardia
verificata, nazionale per le altre regioni), Home riassuntiva, PDF per il
pediatra e backup cifrato con password.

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
- Codice generato (Drift): `dart run build_runner build --force-jit`. Su
  questo PC Windows Smart App Control blocca `gen_snapshot.exe`, quindi
  serve la modalità JIT. Per lo stesso motivo su Windows i test usano la
  SQLite di sistema (`winsqlite3`, vedi `hooks` in `pubspec.yaml`).
- Uso senza rete (web): `web/leo_sw.js` è un service worker di LEO che
  tiene una copia dei file dell'app ("prima la rete", poi la copia). Quello
  di Flutter è disattivato in `web/flutter_bootstrap.js` perché deprecato.
  La pubblicazione usa `--no-web-resources-cdn`: il motore grafico arriva dal
  nostro sito, non da Google.
- I calendari vaccinali stanno in `lib/domain/vaccines/calendars.dart`, con
  fonti e data di aggiornamento; i test in
  `test/domain/vaccine_calendar_test.dart` fissano le date attese.
- Le tabelle OMS si rigenerano con `python tool/genera_oms.py <cartella>`
  dai file del pacchetto ufficiale OMS "anthro".

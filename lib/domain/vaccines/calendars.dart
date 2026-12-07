import 'vaccine_calendar.dart';

/// Calendari vaccinali 0-24 mesi trascritti dalle fonti ufficiali.
///
/// Ogni calendario è versionato (campo [VaccineCalendarData.updated]) e
/// riporta le fonti. Quando una fonte cambia si aggiorna solo questo file
/// e i relativi test (test/domain/vaccine_calendar_test.dart).
///
/// Le chiavi delle dosi ('vaccino-numero') devono restare stabili: sono
/// quelle salvate quando il genitore segna una dose come fatta.

bool _term34(int? ga) => ga == null || ga >= 34 * 7;
bool _pre34(int? ga) => ga != null && ga < 34 * 7;
bool _term37(int? ga) => ga == null || ga >= 37 * 7;
bool _pre37(int? ga) => ga != null && ga < 37 * 7;

const _esavalente = VaccineInfo(
  id: 'esavalente',
  name: 'Esavalente',
  protects:
      'Difterite, tetano, pertosse, poliomielite, Haemophilus influenzae '
      'tipo b, epatite B',
);
const _pneumococco = VaccineInfo(
  id: 'pneumococco',
  name: 'Pneumococco',
  protects: 'Infezioni gravi da pneumococco (meningite, polmonite, sepsi)',
);
const _rotavirus = VaccineInfo(
  id: 'rotavirus',
  name: 'Rotavirus',
  protects: 'Gastroenterite da rotavirus. Si prende per bocca.',
  note:
      '2 o 3 dosi a seconda del vaccino, a distanza di almeno 4 settimane; '
      'il ciclo va completato entro 24 o 32 settimane di vita.',
);
const _menB = VaccineInfo(
  id: 'menb',
  name: 'Meningococco B',
  protects: 'Meningite e sepsi da meningococco di tipo B',
);
const _mprv = VaccineInfo(
  id: 'mprv',
  name: 'Morbillo, parotite, rosolia, varicella',
  protects: 'Morbillo, parotite, rosolia e varicella',
  note: 'La 2ª dose è prevista a 5-6 anni.',
);
const _menAcwy = VaccineInfo(
  id: 'menacwy',
  name: 'Meningococco ACWY',
  protects: 'Meningite e sepsi da meningococco di tipo A, C, W e Y',
);
const _influenza = VaccineInfo(
  id: 'influenza',
  name: 'Influenza',
  protects: 'Influenza stagionale',
  note:
      'Ogni anno durante la campagna (da ottobre), dai 6 mesi. La prima '
      'volta, sotto i 9 anni, le dosi sono due a distanza di 4 settimane.',
);

// ------------------------------------------------------------- Lombardia

/// Regione Lombardia, calendario vaccinale aggiornamento agosto 2026, e
/// DGR XII/6589 del 27/07/2026 (dosi aggiuntive per i nati pretermine).
const lombardiaCalendar = VaccineCalendarData(
  id: 'lombardia-2026-08',
  title: 'Calendario Regione Lombardia',
  updated: 'agosto 2026',
  sources: [
    (
      title: 'Regione Lombardia, Calendario vaccinale (agg. agosto 2026)',
      url:
          'https://www.regione.lombardia.it/sanita/wikivaccini/'
          'vaccinazioni-per-fascia-di-eta/il-calendario-vaccinale',
    ),
    (
      title: 'DGR XII/6589 del 27/07/2026, aggiornamento Piano regionale',
      url:
          'https://storagehub.homnya.net/cmsimage/2026/07/'
          'dl-aggiornamento-del-piano-regionale-di-prevenzione-vaccinale-'
          'di-cui-alla-dgr-n.-xii-3030-del-.pdf',
    ),
  ],
  notes: [
    'In Lombardia gli appuntamenti sono programmati dal centro vaccinale, '
        'che può spostarli: la data esatta è quella che ti comunicano.',
  ],
  vaccines: [
    VaccineInfo(
      id: 'rsv',
      name: 'Anticorpo anti-RSV',
      protects:
          'Bronchiolite da virus respiratorio sinciziale. Non è un vaccino '
          'ma un anticorpo già pronto (nirsevimab), una sola dose.',
      note:
          'La campagna è stagionale (indicativamente ottobre-marzo): chi '
          'nasce in stagione lo riceve al punto nascita, chi nasce prima '
          'dal pediatra o dal centro vaccinale all\'avvio della campagna.',
    ),
    _esavalente,
    VaccineInfo(
      id: 'pneumococco',
      name: 'Pneumococco',
      protects: 'Infezioni gravi da pneumococco (meningite, polmonite, sepsi)',
      note: '3 o 4 dosi a seconda del vaccino usato (con PCV20 sono sempre 4).',
    ),
    _rotavirus,
    _menB,
    _mprv,
    _menAcwy,
    _influenza,
  ],
  rules: [
    DoseRule(vaccine: 'rsv', dose: 1, timing: DoseTiming.rsvSeason),
    // Esavalente: 3 dosi; 4 per i nati a 33 settimane o prima.
    DoseRule(vaccine: 'esavalente', dose: 1, months: 2),
    DoseRule(vaccine: 'esavalente', dose: 2, months: 4, onlyIf: _term34),
    DoseRule(vaccine: 'esavalente', dose: 3, months: 10, onlyIf: _term34),
    DoseRule(
      vaccine: 'esavalente',
      dose: 2,
      months: 3,
      onlyIf: _pre34,
      note: 'Dose in più prevista per i nati a 33 settimane o prima.',
    ),
    DoseRule(vaccine: 'esavalente', dose: 3, months: 4, onlyIf: _pre34),
    DoseRule(vaccine: 'esavalente', dose: 4, months: 10, onlyIf: _pre34),
    // Pneumococco (PCV15): 3 dosi; 4 per i nati a 36 settimane o prima.
    DoseRule(vaccine: 'pneumococco', dose: 1, months: 2),
    DoseRule(vaccine: 'pneumococco', dose: 2, months: 4, onlyIf: _term37),
    DoseRule(vaccine: 'pneumococco', dose: 3, months: 10, onlyIf: _term37),
    DoseRule(
      vaccine: 'pneumococco',
      dose: 2,
      months: 3,
      onlyIf: _pre37,
      note: 'Dose in più prevista per i nati a 36 settimane o prima.',
    ),
    DoseRule(vaccine: 'pneumococco', dose: 3, months: 4, onlyIf: _pre37),
    DoseRule(vaccine: 'pneumococco', dose: 4, months: 10, onlyIf: _pre37),
    // Rotavirus: 2 o 3 dosi tra 2 e 4 mesi.
    DoseRule(vaccine: 'rotavirus', dose: 1, months: 2),
    DoseRule(vaccine: 'rotavirus', dose: 2, months: 3),
    DoseRule(
      vaccine: 'rotavirus',
      dose: 3,
      months: 4,
      optional: true,
      note: 'Solo con i vaccini che prevedono 3 dosi.',
    ),
    DoseRule(vaccine: 'menb', dose: 1, months: 2),
    DoseRule(vaccine: 'menb', dose: 2, months: 4),
    DoseRule(vaccine: 'menb', dose: 3, months: 12),
    DoseRule(vaccine: 'mprv', dose: 1, months: 12),
    DoseRule(vaccine: 'menacwy', dose: 1, months: 12),
    DoseRule(vaccine: 'influenza', dose: 1, timing: DoseTiming.fluSeason),
  ],
);

// -------------------------------------------------------------- Nazionale

/// Calendario Nazionale Vaccinale del PNPV 2023-2025 (Gazzetta Ufficiale
/// n. 194 del 21/08/2023), prorogato fino al 31/12/2026.
const nationalCalendar = VaccineCalendarData(
  id: 'nazionale-2023',
  title: 'Calendario nazionale',
  updated: 'PNPV 2023-2025, prorogato a fine 2026',
  sources: [
    (
      title: 'Calendario Nazionale Vaccinale, G.U. n. 194 del 21/08/2023',
      url:
          'https://www.gazzettaufficiale.it/do/atto/serie_generale/caricaPdf'
          '?cdimg=23A0468500200010110001&dgu=2023-08-21'
          '&art.dataPubblicazioneGazzetta=2023-08-21'
          '&art.codiceRedazionale=23A04685&art.num=1&art.tiposerie=SG',
    ),
  ],
  notes: [
    'Molte regioni offrono anche l\'anticorpo anti-RSV ai neonati e '
        'possono avere tempi diversi: chiedi al pediatra o al centro '
        'vaccinale.',
    'Per i nati pretermine il centro vaccinale può prevedere dosi in più.',
  ],
  vaccines: [
    _esavalente,
    _pneumococco,
    _rotavirus,
    _menB,
    _mprv,
    _menAcwy,
    _influenza,
  ],
  rules: [
    DoseRule(vaccine: 'esavalente', dose: 1, months: 2),
    DoseRule(vaccine: 'esavalente', dose: 2, months: 4),
    DoseRule(vaccine: 'esavalente', dose: 3, months: 10),
    DoseRule(vaccine: 'pneumococco', dose: 1, months: 2),
    DoseRule(vaccine: 'pneumococco', dose: 2, months: 4),
    DoseRule(vaccine: 'pneumococco', dose: 3, months: 10),
    // Rotavirus dalla 6ª settimana, almeno 4 settimane tra le dosi.
    DoseRule(vaccine: 'rotavirus', dose: 1, days: 42),
    DoseRule(vaccine: 'rotavirus', dose: 2, days: 70),
    DoseRule(
      vaccine: 'rotavirus',
      dose: 3,
      days: 98,
      optional: true,
      note: 'Solo con i vaccini che prevedono 3 dosi.',
    ),
    // MenB: dai 2 mesi, 2ª dopo almeno 2 mesi, richiamo a 13-14 mesi.
    DoseRule(vaccine: 'menb', dose: 1, months: 2),
    DoseRule(vaccine: 'menb', dose: 2, months: 4),
    DoseRule(vaccine: 'menb', dose: 3, months: 13),
    DoseRule(vaccine: 'mprv', dose: 1, months: 12),
    DoseRule(vaccine: 'menacwy', dose: 1, months: 12),
    DoseRule(vaccine: 'influenza', dose: 1, timing: DoseTiming.fluSeason),
  ],
);

/// Calendari regionali verificati, per codice regione.
const regionalCalendars = <String, VaccineCalendarData>{
  'lombardia': lombardiaCalendar,
};

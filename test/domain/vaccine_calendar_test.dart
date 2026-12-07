import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:leo/domain/vaccines/calendars.dart';
import 'package:leo/domain/vaccines/vaccine_calendar.dart';

void main() {
  final now = DateTime(2026, 11, 20);
  DateTime d(int y, int m, int g) => DateTime.utc(y, m, g);

  Child child({
    String birth = '2026-08-18',
    int? weeks,
    String? region = 'lombardia',
  }) => Child(
    id: 'c',
    name: 'Sofia',
    birthDate: birth,
    gestationWeeks: weeks,
    gestationDays: weeks == null ? null : 0,
    region: region,
    createdAt: now,
    updatedAt: now,
  );

  VaccineDose rec(String key, String on) => VaccineDose(
    id: key,
    childId: 'c',
    doseKey: key,
    givenOn: on,
    createdAt: now,
    updatedAt: now,
  );

  List<PlannedDose> plan(Child c, {List<VaccineDose> recs = const []}) =>
      VaccinePlanner(calendarFor(c.region).data).plan(c, recs, now);

  Map<String, DateTime> dates(List<PlannedDose> p) => {
    for (final x in p) x.rule.key: x.earliest,
  };

  group('scelta del calendario', () {
    test('Lombardia ha il suo calendario verificato', () {
      final c = calendarFor('lombardia');
      expect(c.data.id, 'lombardia-2026-08');
      expect(c.regionVerified, isTrue);
    });

    test('regione non ancora verificata: nazionale con avviso', () {
      final c = calendarFor('veneto');
      expect(c.data.id, 'nazionale-2023');
      expect(c.regionVerified, isFalse);
    });

    test('nessuna regione: nazionale senza avviso', () {
      final c = calendarFor(null);
      expect(c.data.id, 'nazionale-2023');
      expect(c.regionVerified, isTrue);
    });
  });

  group('Lombardia, nata a termine il 18/08/2026', () {
    final p = dates(plan(child()));

    test('esavalente e pneumococco a 2, 4 e 10 mesi', () {
      for (final v in ['esavalente', 'pneumococco']) {
        expect(p['$v-1'], d(2026, 10, 18));
        expect(p['$v-2'], d(2026, 12, 18));
        expect(p['$v-3'], d(2027, 6, 18));
        expect(p.containsKey('$v-4'), isFalse);
      }
    });

    test('meningococco B a 2, 4 e 12 mesi', () {
      expect(p['menb-1'], d(2026, 10, 18));
      expect(p['menb-2'], d(2026, 12, 18));
      expect(p['menb-3'], d(2027, 8, 18));
    });

    test('MPRV e ACWY a 12 mesi', () {
      expect(p['mprv-1'], d(2027, 8, 18));
      expect(p['menacwy-1'], d(2027, 8, 18));
    });

    test('RSV: nata ad agosto, campagna di ottobre', () {
      expect(p['rsv-1'], d(2026, 10, 1));
    });

    test('influenza: compie 6 mesi a febbraio, in campagna', () {
      expect(p['influenza-1'], d(2027, 2, 18));
    });
  });

  test('RSV: nato a novembre, alla nascita', () {
    expect(dates(plan(child(birth: '2026-11-05')))['rsv-1'], d(2026, 11, 5));
  });

  test('influenza: 6 mesi ad aprile, campagna di ottobre', () {
    final p = dates(plan(child(birth: '2026-10-10')));
    expect(p['influenza-1'], d(2027, 10, 1));
  });

  group('pretermine (Lombardia, DGR 6589/2026)', () {
    test('32 settimane: 4 dosi di esavalente e di pneumococco', () {
      final p = dates(plan(child(weeks: 32)));
      for (final v in ['esavalente', 'pneumococco']) {
        expect(p['$v-1'], d(2026, 10, 18));
        expect(p['$v-2'], d(2026, 11, 18));
        expect(p['$v-3'], d(2026, 12, 18));
        expect(p['$v-4'], d(2027, 6, 18));
      }
    });

    test('35 settimane: 3 di esavalente, 4 di pneumococco', () {
      final p = dates(plan(child(weeks: 35)));
      expect(p.containsKey('esavalente-4'), isFalse);
      expect(p['esavalente-2'], d(2026, 12, 18));
      expect(p['pneumococco-4'], d(2027, 6, 18));
    });

    test('37 settimane o gestazione non indicata: schema standard', () {
      expect(
        dates(plan(child(weeks: 37))).containsKey('pneumococco-4'),
        isFalse,
      );
      expect(dates(plan(child())).containsKey('pneumococco-4'), isFalse);
    });

    test('per i vaccini conta l’età anagrafica, non quella corretta', () {
      // Nato a 30 settimane: la prima dose resta a 2 mesi dalla nascita.
      expect(dates(plan(child(weeks: 30)))['esavalente-1'], d(2026, 10, 18));
    });
  });

  test('chiavi delle dosi uniche in ogni scenario', () {
    for (final w in [null, 30, 35, 40]) {
      for (final r in ['lombardia', null]) {
        final keys = plan(child(weeks: w, region: r)).map((x) => x.rule.key);
        expect(keys.toSet().length, keys.length, reason: 'sett. $w, $r');
      }
    }
  });

  group('stato delle dosi (oggi 20/11/2026)', () {
    final p = {
      for (final x in plan(child(), recs: [rec('esavalente-1', '2026-10-20')]))
        x.rule.key: x,
    };

    test('segnata: fatta', () {
      expect(p['esavalente-1']!.status, DoseStatus.done);
      expect(p['esavalente-1']!.record!.givenOn, '2026-10-20');
    });

    test('data raggiunta da poco: da fare', () {
      expect(p['menb-1']!.status, DoseStatus.due); // dal 18/10, 33 giorni
    });

    test('data futura: prevista', () {
      expect(p['esavalente-2']!.status, DoseStatus.upcoming);
    });

    test('oltre 60 giorni senza segnarla: da verificare', () {
      final later = VaccinePlanner(lombardiaCalendar)
          .plan(child(), const [], DateTime(2026, 12, 20));
      final menb = later.firstWhere((x) => x.rule.key == 'menb-1');
      expect(menb.status, DoseStatus.check);
    });

    test('dose facoltativa mai "da verificare"', () {
      final later = VaccinePlanner(lombardiaCalendar)
          .plan(child(), const [], DateTime(2027, 3, 1));
      final rot3 = later.firstWhere((x) => x.rule.key == 'rotavirus-3');
      expect(rot3.status, DoseStatus.due);
    });
  });

  test('gruppi per appuntamento: a 2 mesi quattro vaccini', () {
    final groups = VaccinePlanner.groups(plan(child()));
    expect(groups.first.timing, DoseTiming.rsvSeason);
    final twoMonths = groups.firstWhere((g) => g.earliest == d(2026, 10, 18));
    expect(twoMonths.doses.map((x) => x.rule.vaccine).toSet(), {
      'esavalente',
      'pneumococco',
      'rotavirus',
      'menb',
    });
  });

  test('nazionale: rotavirus dalla 6ª settimana, MenB richiamo a 13 mesi', () {
    final p = dates(plan(child(region: null)));
    expect(p['rotavirus-1'], d(2026, 9, 29));
    expect(p['menb-3'], d(2027, 9, 18));
    expect(p.containsKey('rsv-1'), isFalse);
  });

  test('dosi totali per vaccino (per non scrivere "1ª dose" se unica)', () {
    final p = {for (final x in plan(child())) x.rule.key: x};
    expect(p['rsv-1']!.totalDoses, 1);
    expect(p['mprv-1']!.totalDoses, 1);
    expect(p['esavalente-1']!.totalDoses, 3);
    expect(p['rotavirus-1']!.totalDoses, 3);
  });
}

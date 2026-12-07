import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:leo/data/leo_repository.dart';

void main() {
  late LeoDatabase db;
  late LeoRepository repo;
  late DateTime now;
  late String childId;

  setUp(() async {
    db = LeoDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 30, 15, 0);
    repo = LeoRepository(db, clock: () => now);
    childId = await repo.addChild(
      name: ' Sofia ',
      birthDate: '2026-08-18',
      sex: Sex.female,
      gestationWeeks: 39,
    );
  });

  tearDown(() => db.close());

  group('bambini', () {
    test('si possono avere più bambini', () async {
      await repo.addChild(name: 'Leo', birthDate: '2026-08-18');
      final children = await repo.watchChildren().first;
      expect(children.map((c) => c.name), ['Sofia', 'Leo']);
    });

    test('rifiuta date di nascita non valide', () {
      expect(
        () => repo.addChild(name: 'X', birthDate: '2026-02-30'),
        throwsArgumentError,
      );
      expect(
        () => repo.addChild(name: 'X', birthDate: '30/11/2026'),
        throwsArgumentError,
      );
    });
  });

  group('eventi', () {
    test('un sonno resta aperto finché non viene fermato', () async {
      final id = await repo.addEvent(
        childId: childId,
        type: EventType.sleep,
        startAt: DateTime(2026, 11, 30, 13, 0),
      );
      expect(await repo.watchOngoing(childId).first, hasLength(1));

      await repo.stopEvent(id, endAt: DateTime(2026, 11, 30, 14, 30));
      expect(await repo.watchOngoing(childId).first, isEmpty);

      final e = (await repo.watchEventsOfDay(childId, now).first).single;
      expect(e.endAt!.difference(e.startAt), const Duration(minutes: 90));
    });

    test('un pannolino non è un evento in corso', () async {
      await repo.addEvent(
        childId: childId,
        type: EventType.diaper,
        details: {'pee': true, 'poo': false},
      );
      expect(await repo.watchOngoing(childId).first, isEmpty);
      final e = (await repo.watchEventsOfDay(childId, now).first).single;
      expect(LeoRepository.decodeDetails(e), {'pee': true, 'poo': false});
    });

    test(
      'il sonno a cavallo della mezzanotte compare in entrambi i giorni',
      () async {
        await repo.addEvent(
          childId: childId,
          type: EventType.sleep,
          startAt: DateTime(2026, 11, 29, 22, 0),
          endAt: DateTime(2026, 11, 30, 5, 0),
        );
        await repo.addEvent(
          childId: childId,
          type: EventType.diaper,
          startAt: DateTime(2026, 11, 29, 21, 0),
        );
        expect(
          await repo.watchEventsOfDay(childId, DateTime(2026, 11, 29)).first,
          hasLength(2),
        );
        final today = await repo.watchEventsOfDay(childId, now).first;
        expect(today.map((e) => e.type), [EventType.sleep]);
        expect(
          await repo.watchEventsOfDay(childId, DateTime(2026, 11, 28)).first,
          isEmpty,
        );
      },
    );

    test('la fine non può precedere l’inizio', () {
      expect(
        () => repo.addEvent(
          childId: childId,
          type: EventType.sleep,
          startAt: DateTime(2026, 11, 30, 10),
          endAt: DateTime(2026, 11, 30, 9),
        ),
        throwsArgumentError,
      );
    });

    test('cancellare e annullare', () async {
      final id = await repo.addEvent(childId: childId, type: EventType.note);
      await repo.deleteEvent(id);
      expect(await repo.watchEventsOfDay(childId, now).first, isEmpty);
      await repo.restoreEvent(id);
      expect(await repo.watchEventsOfDay(childId, now).first, hasLength(1));
    });

    test('la pulizia elimina solo i cancellati da più di 7 giorni', () async {
      final vecchio = await repo.addEvent(
        childId: childId,
        type: EventType.note,
      );
      await repo.deleteEvent(vecchio);
      now = now.add(const Duration(days: 6));
      final recente = await repo.addEvent(
        childId: childId,
        type: EventType.note,
      );
      await repo.deleteEvent(recente);
      now = now.add(const Duration(days: 2));

      await repo.purgeDeleted();
      final rimasti = await db.select(db.diaryEvents).get();
      expect(rimasti.map((e) => e.id), [recente]);
    });

    test('il database rifiuta eventi di un bambino inesistente', () {
      expect(
        () => repo.addEvent(childId: 'nessuno', type: EventType.note),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('misure', () {
    test('basta una sola misura', () async {
      await repo.addMeasurement(childId: childId, weightGrams: 5830);
      await repo.addMeasurement(childId: childId, lengthMm: 620);
      final list = await repo.watchMeasurements(childId).first;
      expect(list, hasLength(2));
      expect(list.first.lengthMm, isNull);
      expect(list.last.weightGrams, isNull);
    });

    test('senza nessuna misura non si salva', () {
      expect(() => repo.addMeasurement(childId: childId), throwsArgumentError);
    });

    test('anche il database rifiuta una riga vuota', () {
      expect(
        () => db
            .into(db.measurements)
            .insert(
              MeasurementsCompanion.insert(
                id: 'x',
                childId: childId,
                measuredAt: now,
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('misure negative rifiutate', () {
      expect(
        () => repo.addMeasurement(childId: childId, weightGrams: -10),
        throwsA(isA<SqliteException>()),
      );
    });

    test('cancellare e annullare', () async {
      final id = await repo.addMeasurement(childId: childId, weightGrams: 6000);
      await repo.deleteMeasurement(id);
      expect(await repo.watchMeasurements(childId).first, isEmpty);
      await repo.restoreMeasurement(id);
      expect(await repo.watchMeasurements(childId).first, hasLength(1));
    });
  });

  test('gli istanti non dipendono dal fuso: tornano uguali', () async {
    final t = DateTime.utc(2026, 3, 29, 1, 30); // notte del cambio d'ora
    final id = await repo.addEvent(
      childId: childId,
      type: EventType.note,
      startAt: t,
    );
    final e = await (db.select(
      db.diaryEvents,
    )..where((r) => r.id.equals(id))).getSingle();
    expect(e.startAt.isAtSameMomentAs(t), isTrue);
  });

  group('vaccini', () {
    test('segnare una dose due volte la corregge, non la duplica', () async {
      await repo.markVaccineDose(
        childId: childId,
        doseKey: 'esavalente-1',
        givenOn: '2026-10-18',
      );
      await repo.markVaccineDose(
        childId: childId,
        doseKey: 'esavalente-1',
        givenOn: '2026-10-20',
        note: 'centro vaccinale',
      );
      final doses = await repo.watchVaccineDoses(childId).first;
      expect(doses, hasLength(1));
      expect(doses.single.givenOn, '2026-10-20');
      expect(doses.single.note, 'centro vaccinale');
    });

    test('cancellare e annullare una dose', () async {
      final id = await repo.markVaccineDose(
        childId: childId,
        doseKey: 'menb-1',
        givenOn: '2026-10-20',
      );
      await repo.deleteVaccineDose(id);
      expect(await repo.watchVaccineDoses(childId).first, isEmpty);
      await repo.restoreVaccineDose(id);
      expect(await repo.watchVaccineDoses(childId).first, hasLength(1));
    });

    test('data non valida rifiutata', () {
      expect(
        () => repo.markVaccineDose(
          childId: childId,
          doseKey: 'menb-1',
          givenOn: '20/10/2026',
        ),
        throwsArgumentError,
      );
    });

    test('la regione si salva nel profilo', () async {
      final id = await repo.addChild(
        name: 'Luca',
        birthDate: '2026-09-01',
        region: 'lombardia',
      );
      final c = (await repo.watchChildren().first).firstWhere(
        (c) => c.id == id,
      );
      expect(c.region, 'lombardia');
    });
  });
}

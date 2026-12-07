import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/backup.dart';
import 'package:leo/data/database.dart';
import 'package:leo/data/leo_repository.dart';

void main() {
  // Poche iterazioni nei test: la cifratura è la stessa, solo più veloce.
  const iterations = 1000;
  const password = 'nanna-e-latte';
  late LeoDatabase source;
  late LeoRepository repo;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    source = LeoDatabase(NativeDatabase.memory());
    repo = LeoRepository(source);
    final id = await repo.addChild(
      name: 'Sofia',
      birthDate: '2026-08-18',
      sex: Sex.female,
    );
    await repo.addEvent(
      childId: id,
      type: EventType.diaper,
      details: {'pee': true, 'poo': true},
      note: 'tutto ok',
    );
    await repo.addMeasurement(childId: id, weightGrams: 6100);
    await repo.markVaccineDose(
      childId: id,
      doseKey: 'esavalente-1',
      givenOn: '2026-10-18',
    );
    final deleted = await repo.addEvent(childId: id, type: EventType.note);
    await repo.deleteEvent(deleted);
  });

  tearDown(() => source.close());

  test('esporta e ripristina in un database vuoto', () async {
    final file = await BackupService(
      source,
      iterations: iterations,
    ).export(password);

    // Il contenuto non è leggibile senza password.
    final text = utf8.decode(file);
    expect(text, isNot(contains('Sofia')));
    expect(text, isNot(contains('tutto ok')));
    expect(jsonDecode(text)['format'], 'leo-backup');

    final target = LeoDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    final r = await BackupService(target).restore(file, password);
    expect(
      r.added,
      4,
    ); // bambino, pannolino, misura, dose (non la nota cancellata)

    final children = await target.select(target.children).get();
    expect(children.single.name, 'Sofia');
    expect(children.single.sex, Sex.female);
    final events = await target.select(target.diaryEvents).get();
    expect(events.single.note, 'tutto ok');
    expect(LeoRepository.decodeDetails(events.single), {
      'pee': true,
      'poo': true,
    });
    final m = await target.select(target.measurements).getSingle();
    expect(m.weightGrams, 6100);
    final dose = await target.select(target.vaccineDoses).getSingle();
    expect((dose.doseKey, dose.givenOn), ('esavalente-1', '2026-10-18'));
  });

  test('password sbagliata: errore chiaro, nessun dato toccato', () async {
    final file = await BackupService(
      source,
      iterations: iterations,
    ).export(password);
    final target = LeoDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    await expectLater(
      BackupService(target).restore(file, 'password-errata'),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.wrongPassword,
        ),
      ),
    );
    expect(await target.select(target.children).get(), isEmpty);
  });

  test('intestazione alterata: il file non si apre', () async {
    final file = await BackupService(
      source,
      iterations: iterations,
    ).export(password);
    final j = jsonDecode(utf8.decode(file)) as Map<String, dynamic>;
    // Cambio un campo che non entra nella chiave: lo blocca l'AAD.
    (j['cipher'] as Map)['name'] = 'aes-256-gcm-modificato';
    await expectLater(
      BackupService(source)
          .restore(Uint8List.fromList(utf8.encode(jsonEncode(j))), password),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.wrongPassword,
        ),
      ),
    );
  });

  test('file qualsiasi: "non è un backup di LEO"', () async {
    await expectLater(
      BackupService(source)
          .restore(Uint8List.fromList(utf8.encode('ciao')), password),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.notABackup,
        ),
      ),
    );
  });

  test('password troppo corta rifiutata', () {
    expect(
      () => BackupService(source, iterations: iterations).export('1234'),
      throwsA(isA<BackupException>()),
    );
  });

  test(
    'ripristino sullo stesso database: niente doppioni, vince il più recente',
    () async {
      final service = BackupService(source, iterations: iterations);
      final file = await service.export(password);

      // Dopo il backup modifico il nome: il dato locale è più recente.
      final c = (await repo.watchChildren().first).single;
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await repo.updateChild(c.copyWith(name: 'Sofia Maria'));

      final r = await service.restore(file, password);
      expect(r.added, 0);
      expect(r.updated, 0);
      final children = await source.select(source.children).get();
      expect(children.single.name, 'Sofia Maria');
    },
  );
}

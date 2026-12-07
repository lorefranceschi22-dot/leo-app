import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:leo/data/leo_repository.dart';

/// Un database creato dalla versione 1 dell'app (schema salvato in
/// fixtures/schema_v1.sql) deve aggiornarsi senza perdere dati.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  LeoDatabase openV1WithData() {
    final statements =
        File('test/data/fixtures/schema_v1.sql')
            .readAsStringSync()
            .split(';\n')
            .map((s) => s.trim().replaceAll(RegExp(r';$'), ''))
            .where((s) => s.isNotEmpty)
            .toList()
          // prima le tabelle, poi gli indici
          ..sort(
            (a, b) => (a.startsWith('CREATE TABLE') ? 0 : 1).compareTo(
              b.startsWith('CREATE TABLE') ? 0 : 1,
            ),
          );
    return LeoDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final s in statements) {
            raw.execute(s);
          }
          raw.execute(
            "INSERT INTO children (id, created_at, updated_at, name, "
            "birth_date) VALUES ('c1', 1, 1, 'Sofia', '2026-08-18')",
          );
          raw.execute(
            "INSERT INTO diary_events (id, created_at, updated_at, child_id, "
            "type, start_at) VALUES ('e1', 1, 1, 'c1', 'diaper', 1)",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
  }

  test(
    'da v1 a v2: i dati restano, regione vuota, vaccini disponibili',
    () async {
      final db = openV1WithData();
      addTearDown(db.close);
      final repo = LeoRepository(db);

      final child = (await repo.watchChildren().first).single;
      expect(child.name, 'Sofia');
      expect(child.region, isNull);
      expect(await db.select(db.diaryEvents).get(), hasLength(1));

      await repo.updateChild(child.copyWith(region: const Value('lombardia')));
      expect((await repo.watchChildren().first).single.region, 'lombardia');

      await repo.markVaccineDose(
        childId: 'c1',
        doseKey: 'esavalente-1',
        givenOn: '2026-10-20',
      );
      expect(await repo.watchVaccineDoses('c1').first, hasLength(1));

      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 2);
    },
  );
}

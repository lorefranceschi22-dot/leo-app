import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Children, DiaryEvents, Measurements, VaccineDoses])
class LeoDatabase extends _$LeoDatabase {
  /// Per i test: database in memoria passato dall'esterno.
  LeoDatabase(super.executor);

  /// Database dell'app: file SQLite sul telefono, IndexedDB/OPFS nel browser.
  LeoDatabase.open()
    : super(
        driftDatabase(
          name: 'leo',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  /// 1: bambini, eventi, misure.
  /// 2: regione del bambino e dosi di vaccino registrate.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes(m);
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(children, children.region);
        await m.createTable(vaccineDoses);
        await customStatement(_vaccineIndex);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static const _vaccineIndex =
      'CREATE INDEX IF NOT EXISTS idx_vaccine_doses_child '
      'ON vaccine_doses (child_id, dose_key)';

  Future<void> _createIndexes(Migrator m) async {
    await customStatement(
      'CREATE INDEX idx_events_child_start '
      'ON diary_events (child_id, start_at)',
    );
    await customStatement(
      'CREATE INDEX idx_measurements_child_date '
      'ON measurements (child_id, measured_at)',
    );
    await customStatement(_vaccineIndex);
  }
}

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Children, DiaryEvents, Measurements])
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

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX idx_events_child_start '
        'ON diary_events (child_id, start_at)',
      );
      await customStatement(
        'CREATE INDEX idx_measurements_child_date '
        'ON measurements (child_id, measured_at)',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

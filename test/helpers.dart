import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:leo/data/database.dart';
import 'package:leo/data/leo_repository.dart';
import 'package:leo/main.dart';
import 'package:leo/state/app_state.dart';
import 'package:material_ui/material_ui.dart';

/// App di prova con database in memoria.
class TestApp {
  TestApp() : db = LeoDatabase(NativeDatabase.memory()) {
    repo = LeoRepository(db);
  }

  final LeoDatabase db;
  late final LeoRepository repo;
  late AppState state;

  static Future<void> setUpAll() async {
    await initializeDateFormatting('it');
    // Ogni test usa un proprio database in memoria: l'avviso non serve.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  /// Le query di drift girano fuori dal tempo simulato dei test: le lascio
  /// finire e poi aggiorno lo schermo. Con [animating] (timer a schermo)
  /// non si aspetta che tutto sia fermo, si avanza solo di poco.
  Future<void> settle(WidgetTester tester, {bool animating = false}) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      if (animating) {
        for (var j = 0; j < 10; j++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      } else {
        await tester.pumpAndSettle();
      }
    }
  }

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Lo stato ascolta il database: lo creo nel tempo reale, come drift.
    state = (await tester.runAsync(() async => AppState(repo)))!;
    await tester.pumpWidget(LeoApp(state: state));
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      state.dispose();
      await db.close();
    });
  }
}

Finder nav(String label) => find.widgetWithText(NavigationDestination, label);

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:leo/data/database.dart';
import 'package:leo/data/leo_repository.dart';
import 'package:leo/domain/child_age.dart';
import 'package:leo/main.dart';
import 'package:leo/state/app_state.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late LeoDatabase db;
  late LeoRepository repo;
  late AppState state;

  setUpAll(() async {
    await initializeDateFormatting('it');
    // Ogni test usa un proprio database in memoria: l'avviso non serve.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() {
    db = LeoDatabase(NativeDatabase.memory());
    repo = LeoRepository(db);
  });

  /// Le query di drift girano fuori dal tempo simulato dei test:
  /// le lascio finire e poi aggiorno lo schermo.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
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

  Finder nav(String label) => find.widgetWithText(NavigationDestination, label);

  testWidgets('primo avvio: benvenuto, profilo minimo, poi Home', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Benvenuto in LEO'), findsOneWidget);

    // Senza dati il salvataggio è bloccato.
    await tester.ensureVisible(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.text('Inserisci il nome'), findsOneWidget);
    expect(find.text('Scegli la data di nascita'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Sofia');
    await tester.ensureVisible(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    await settle(tester);

    expect(find.text('Ciao!'), findsOneWidget);
    expect(find.text('Sofia'), findsOneWidget);
    expect(find.text('Primo giorno di vita'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Home mostra età ed età corretta del pretermine', (tester) async {
    final birth = DateTime.now().subtract(const Duration(days: 120));
    await tester.runAsync(
      () => repo.addChild(
        name: 'Leo',
        birthDate: formatYmd(birth),
        gestationWeeks: 32,
        gestationDays: 0,
      ),
    );
    await start(tester);

    expect(find.text('Leo'), findsOneWidget);
    expect(find.textContaining('Età corretta:'), findsOneWidget);

    for (final label in ['Home', 'Diario', 'Crescita', 'Profilo']) {
      expect(nav(label), findsOneWidget);
    }
    await tester.tap(nav('Diario'));
    await tester.pumpAndSettle();
    expect(find.text('Nessun evento registrato oggi.'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Profilo: aggiungo un secondo bambino e lo seleziono', (
    tester,
  ) async {
    await tester.runAsync(
      () => repo.addChild(name: 'Sofia', birthDate: '2026-08-18'),
    );
    await start(tester);

    await tester.tap(nav('Profilo'));
    await tester.pumpAndSettle();
    expect(find.text('Selezionato'), findsOneWidget);

    await tester.tap(find.text('Aggiungi bambino'));
    await tester.pumpAndSettle();
    expect(find.text('Nuovo bambino'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Luca');
    await tester.ensureVisible(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    await settle(tester);

    expect(find.text('Sofia'), findsOneWidget);
    expect(find.text('Luca'), findsOneWidget);
    expect(state.selected?.name, 'Luca');
    await finish(tester);
  });

  testWidgets('elimino un profilo e annullo', (tester) async {
    late String id;
    await tester.runAsync(() async {
      await repo.addChild(name: 'Sofia', birthDate: '2026-08-18');
      id = await repo.addChild(name: 'Luca', birthDate: '2026-09-01');
    });
    await start(tester);
    await tester.tap(nav('Profilo'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Modifica').last);
    await tester.pumpAndSettle();
    expect(find.text('Modifica profilo'), findsOneWidget);
    await tester.tap(find.byTooltip('Elimina'));
    await tester.pumpAndSettle();
    expect(find.text('Eliminare il profilo di Luca?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Elimina'));
    await settle(tester);

    expect(find.text('Luca'), findsNothing);
    expect(find.text('Profilo di Luca eliminato'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Annulla'));
    await settle(tester);
    expect(state.children.map((c) => c.id), contains(id));
    await finish(tester);
  });
}

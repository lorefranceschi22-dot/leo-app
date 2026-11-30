import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:leo/data/leo_repository.dart';
import 'package:leo/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late LeoDatabase db;
  late LeoRepository repo;

  setUp(() {
    db = LeoDatabase(NativeDatabase.memory());
    repo = LeoRepository(db);
  });

  Future<void> closeDb(WidgetTester tester) async {
    // Chiude le query in ascolto prima di chiudere il database.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1)); // timer interni di drift
    await tester.runAsync(db.close);
  }

  testWidgets('la navigazione mostra le quattro sezioni e cambia schermata', (
    tester,
  ) async {
    await tester.pumpWidget(LeoApp(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Ciao!'), findsOneWidget);
    for (final label in ['Home', 'Diario', 'Crescita', 'Profilo']) {
      expect(find.widgetWithText(NavigationDestination, label), findsOneWidget);
    }

    await tester.tap(find.widgetWithText(NavigationDestination, 'Diario'));
    await tester.pumpAndSettle();
    expect(find.text('Nessun evento registrato oggi.'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Crescita'));
    await tester.pumpAndSettle();
    expect(find.text('Nessuna misura registrata.'), findsOneWidget);

    await closeDb(tester);
  });

  testWidgets('il profilo legge i bambini dal database', (tester) async {
    await tester.runAsync(
      () => repo.addChild(name: 'Sofia', birthDate: '2026-08-18'),
    );
    await tester.pumpWidget(LeoApp(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profilo'));
    await tester.pumpAndSettle();
    // La query gira fuori dal tempo simulato dei test: le lascio finire.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text('Sofia'), findsOneWidget);

    await closeDb(tester);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late TestApp app;

  setUpAll(TestApp.setUpAll);

  setUp(() => app = TestApp());

  Future<void> openDiario(WidgetTester tester) async {
    await tester.runAsync(
      () => app.repo.addChild(name: 'Sofia', birthDate: '2026-08-18'),
    );
    await app.start(tester);
    await tester.tap(nav('Diario'));
    await app.settle(tester);
  }

  /// Pulsante rapido in basso (il testo compare anche nel riepilogo).
  Finder quick(String label) =>
      find.descendant(of: find.byType(GridView), matching: find.text(label));

  Future<void> save(WidgetTester tester, {bool animating = false}) async {
    await tester.ensureVisible(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    await app.settle(tester, animating: animating);
  }

  testWidgets('pannolino in due tocchi, poi annulla', (tester) async {
    await openDiario(tester);
    expect(find.text('Nessun evento registrato oggi.'), findsOneWidget);

    await tester.tap(quick('Pannolino'));
    await tester.pumpAndSettle();
    await save(tester);

    expect(find.text('Registrato: Pannolino'), findsOneWidget);
    expect(find.text('Pipì'), findsOneWidget);
    expect(find.text('1 pannolino'), findsOneWidget);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Annulla'));
    await app.settle(tester);
    expect(find.text('Pipì'), findsNothing);
    expect(find.text('0 pannolini'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('biberon: senza ml non salva, con 120 ml sì', (tester) async {
    await openDiario(tester);
    await tester.tap(quick('Biberon'));
    await tester.pumpAndSettle();

    await save(tester);
    expect(find.text('Inserisci i ml (1–500)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '120 ml'));
    await tester.tap(find.text('Formula'));
    await tester.pumpAndSettle();
    await save(tester);

    expect(find.text('120 ml · Formula'), findsOneWidget);
    expect(find.text('1 biberon · 120 ml'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('allattamento col timer: avvio, cambio lato, fine', (
    tester,
  ) async {
    await openDiario(tester);
    await tester.tap(quick('Allattamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avvia SX'));
    await app.settle(tester, animating: true);

    expect(find.text('In corso'), findsOneWidget);
    expect(find.text('Passa a DX'), findsOneWidget);

    await tester.tap(find.text('Passa a DX'));
    await app.settle(tester, animating: true);
    expect(find.text('Passa a SX'), findsOneWidget);

    await tester.tap(find.text('Pausa'));
    await app.settle(tester, animating: true);
    expect(find.text('In pausa'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Fine'));
    await app.settle(tester);
    expect(find.text('In corso'), findsNothing);
    expect(find.text('1 poppata · 0 min'), findsOneWidget);

    final events = await tester.runAsync(
      () => app.db.select(app.db.diaryEvents).get(),
    );
    expect(events!.single.endAt, isNotNull);

    // La prossima volta LEO ricorda l'ultimo lato.
    await tester.tap(quick('Allattamento'));
    await tester.pumpAndSettle();
    expect(find.text('Ultima volta: Destro'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('allattamento a mano: minuti per lato', (tester) async {
    await openDiario(tester);
    await tester.tap(quick('Allattamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A mano'));
    await tester.pumpAndSettle();

    await save(tester);
    expect(find.text('Inserisci i minuti di almeno un lato'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Minuti SX'), '10');
    await tester.enterText(find.widgetWithText(TextField, 'Minuti DX'), '5');
    await save(tester);

    expect(find.text('SX 10 min · DX 5 min'), findsOneWidget);
    expect(find.text('1 poppata · 15 min'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('sonno: avvio ora e fine', (tester) async {
    await openDiario(tester);
    await tester.tap(quick('Sonno'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inizia ora'));
    await app.settle(tester, animating: true);
    expect(find.text('In corso'), findsOneWidget);

    // Un secondo sonno non si può avviare.
    await tester.tap(quick('Sonno'));
    await app.settle(tester, animating: true);
    expect(find.text('Già in corso'), findsOneWidget);
    Navigator.of(tester.element(find.text('Già in corso'))).pop();
    await app.settle(tester, animating: true);

    await tester.tap(find.widgetWithText(FilledButton, 'Fine'));
    await app.settle(tester);
    expect(find.text('In corso'), findsNothing);
    await app.finish(tester);
  });

  testWidgets('misure: basta il peso, scritto con la virgola', (tester) async {
    await openDiario(tester);
    await tester.tap(quick('Misure'));
    await tester.pumpAndSettle();

    await save(tester);
    expect(find.text('Inserisci almeno una misura'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Peso (kg)'), '5,83');
    await save(tester);
    expect(find.text('5,83 kg'), findsOneWidget);

    final m = await tester.runAsync(
      () => app.db.select(app.db.measurements).getSingle(),
    );
    expect(m!.weightGrams, 5830);
    expect(m.lengthMm, isNull);
    await app.finish(tester);
  });

  testWidgets('altro: temperatura fuori scala rifiutata', (tester) async {
    await openDiario(tester);
    await tester.tap(quick('Altro'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Temperatura (°C)'),
      '48',
    );
    await save(tester);
    expect(find.text('Valore tra 34 e 43 °C'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Temperatura (°C)'),
      '37,5',
    );
    await save(tester);
    expect(find.text('37,5 °C'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('modifica e cancellazione di una voce', (tester) async {
    await openDiario(tester);
    await tester.runAsync(() async {
      final c = (await app.repo.watchChildren().first).single;
      await app.repo.addEvent(
        childId: c.id,
        type: EventType.diaper,
        details: {'pee': true, 'poo': false},
      );
    });
    await app.settle(tester);

    await tester.tap(find.text('Pipì'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrambi'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.text('Entrambi'), findsOneWidget);

    await tester.tap(find.text('Entrambi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Elimina'));
    await app.settle(tester);
    expect(find.text('Eliminato: Pannolino'), findsOneWidget);
    expect(find.text('Nessun evento registrato oggi.'), findsOneWidget);
    await app.finish(tester);
  });

  Future<int> eventCount(WidgetTester tester) async =>
      (await tester.runAsync(() => app.db.select(app.db.diaryEvents).get()))!
          .length;

  // Due tocchi rapidi sullo stesso pulsante non devono creare due eventi.
  // Qui il database in memoria risponde subito; il caso lento (database
  // del browser) è coperto in sheet_common_test.dart.
  for (final (sheet, button) in [
    ('Pannolino', 'Salva'),
    ('Allattamento', 'Avvia SX'),
    ('Sonno', 'Inizia ora'),
  ]) {
    testWidgets('$sheet: doppio tocco su "$button" registra un solo evento', (
      tester,
    ) async {
      await openDiario(tester);
      await tester.tap(quick(sheet));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(button));
      await tester.tap(find.text(button));
      await tester.tap(find.text(button));
      await app.settle(tester, animating: true);

      expect(await eventCount(tester), 1);
      await app.finish(tester);
    });
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late TestApp app;

  setUpAll(TestApp.setUpAll);
  setUp(() => app = TestApp());

  Future<String> openHome(WidgetTester tester) async {
    late String id;
    await tester.runAsync(() async {
      id = await app.repo.addChild(name: 'Sofia', birthDate: '2026-08-18');
    });
    await app.start(tester);
    return id;
  }

  Finder quick(String label) =>
      find.descendant(of: find.byType(GridView), matching: find.text(label));

  testWidgets('Home vuota: "ancora niente" e pulsanti rapidi', (tester) async {
    await openHome(tester);
    expect(find.text('Ultima poppata'), findsOneWidget);
    expect(find.text('Ultimo sonno'), findsOneWidget);
    expect(find.text('Ultima misura'), findsOneWidget);
    expect(find.text('Ancora niente'), findsNWidgets(3));
    expect(quick('Pannolino'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('biberon registrato dalla Home: riepilogo e ultima poppata', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(quick('Biberon'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '120 ml'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    await app.settle(tester);

    expect(find.text('Registrato: Biberon'), findsOneWidget);
    expect(find.text('1 biberon · 120 ml'), findsOneWidget);
    expect(find.textContaining('Biberon: 120 ml'), findsOneWidget);
    // L'orario proposto è arrotondato al minuto: "meno di 1 min" o "1 min".
    expect(
      find.textContaining(RegExp(r'(meno di 1|1) min fa')),
      findsOneWidget,
    );
    await app.finish(tester);
  });

  testWidgets('sonno in corso: scheda col timer, niente "ultimo sonno"', (
    tester,
  ) async {
    final id = await openHome(tester);
    await tester.runAsync(
      () => app.repo.addEvent(
        childId: id,
        type: EventType.sleep,
        startAt: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
    );
    await app.settle(tester, animating: true);
    expect(find.text('In corso'), findsOneWidget);
    expect(find.text('Ultimo sonno'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Fine'));
    await app.settle(tester);
    expect(find.text('Ultimo sonno'), findsOneWidget);
    expect(find.text('Sonno 20 min'), findsOneWidget); // riepilogo di oggi
    expect(find.textContaining('finito alle'), findsOneWidget);
    await app.finish(tester);
  });
}

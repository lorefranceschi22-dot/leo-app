import 'package:flutter_test/flutter_test.dart';
import 'package:leo/domain/child_age.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  late TestApp app;

  setUpAll(TestApp.setUpAll);
  setUp(() => app = TestApp());

  /// Bambino di circa 70 giorni: le vaccinazioni dei 2 mesi sono "da fare".
  Future<void> openWith(WidgetTester tester, {String? region}) async {
    final birth = DateTime.now().subtract(const Duration(days: 70));
    await tester.runAsync(
      () => app.repo.addChild(
        name: 'Sofia',
        birthDate: formatYmd(birth),
        region: region,
      ),
    );
    await app.start(tester);
  }

  Future<void> goVaccini(WidgetTester tester) async {
    await tester.tap(nav('Vaccini'));
    await app.settle(tester);
  }

  testWidgets('Lombardia: calendario, segno una dose come fatta e annullo', (
    tester,
  ) async {
    await openWith(tester, region: 'lombardia');
    await goVaccini(tester);

    expect(
      find.text('Calendario Regione Lombardia · aggiornato agosto 2026'),
      findsOneWidget,
    );
    expect(find.text('2 mesi'), findsOneWidget);
    expect(find.text('Esavalente · 1ª dose'), findsOneWidget);
    expect(find.textContaining('Da fare: dal'), findsWidgets);

    await tester.ensureVisible(find.text('Esavalente · 1ª dose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esavalente · 1ª dose'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Protegge da: Difterite'), findsOneWidget);
    await tester.ensureVisible(find.text('Segna come fatta').last);
    await tester.tap(find.widgetWithText(FilledButton, 'Segna come fatta'));
    await app.settle(tester);

    expect(find.textContaining('segnata come fatta'), findsOneWidget);
    expect(find.textContaining('Fatta il'), findsOneWidget);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Annulla'));
    await app.settle(tester);
    expect(find.textContaining('Fatta il'), findsNothing);
    await app.finish(tester);
  });

  testWidgets('regione non verificata: nazionale con avviso', (tester) async {
    await openWith(tester, region: 'veneto');
    await goVaccini(tester);
    expect(find.textContaining('Calendario nazionale'), findsOneWidget);
    expect(
      find.textContaining('Per Veneto non abbiamo ancora verificato'),
      findsOneWidget,
    );
    await app.finish(tester);
  });

  testWidgets('senza regione: invito a indicarla', (tester) async {
    await openWith(tester);
    await goVaccini(tester);
    expect(find.text('Indica la regione'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('Home: riquadro prossime vaccinazioni', (tester) async {
    await openWith(tester, region: 'lombardia');
    await tester.scrollUntilVisible(
      find.text('Prossime vaccinazioni'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Prossime vaccinazioni'), findsOneWidget);
    // Il primo appuntamento non segnato dipende dal mese di nascita (RSV
    // alla nascita o a ottobre, oppure i 2 mesi): basta che ci sia la data.
    expect(find.textContaining(' · dal '), findsOneWidget);
    await app.finish(tester);
  });
}

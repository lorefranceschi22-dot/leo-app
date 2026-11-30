import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';

import 'package:leo/features/crescita/growth_chart.dart';

import '../helpers.dart';

void main() {
  late TestApp app;

  setUpAll(TestApp.setUpAll);
  setUp(() => app = TestApp());

  Future<void> openCrescita(
    WidgetTester tester, {
    Sex? sex = Sex.male,
    int? weightGrams,
  }) async {
    await tester.runAsync(() async {
      final id = await app.repo.addChild(
        name: 'Leo',
        birthDate: '2026-08-01',
        sex: sex,
      );
      if (weightGrams != null) {
        await app.repo.addMeasurement(
          childId: id,
          measuredAt: DateTime(2026, 8, 1, 10),
          weightGrams: weightGrams,
        );
      }
    });
    await app.start(tester);
    await tester.tap(nav('Crescita'));
    await app.settle(tester);
  }

  testWidgets('senza misure: invito ad aggiungerne una', (tester) async {
    await openCrescita(tester);
    expect(
      find.text('Nessuna misura di questo tipo. Basta registrarne una.'),
      findsOneWidget,
    );
    await app.finish(tester);
  });

  testWidgets('il percentile compare solo al tocco, con la spiegazione', (
    tester,
  ) async {
    await openCrescita(tester, weightGrams: 3346); // mediana OMS alla nascita
    expect(find.text('3,35 kg'), findsOneWidget);
    expect(find.textContaining('percentile OMS'), findsOneWidget); // legenda
    expect(find.textContaining('circa 50°'), findsNothing);
    expect(find.textContaining('Fonte: OMS'), findsOneWidget);

    await tester.tap(find.text('3,35 kg'));
    await tester.pumpAndSettle();
    expect(find.text('circa 50° percentile'), findsOneWidget);
    expect(find.textContaining('circa 50 bambini su 100'), findsOneWidget);
    expect(find.textContaining('parlane con il pediatra'), findsOneWidget);

    await tester.tap(find.text('Chiudi'));
    await tester.pumpAndSettle();
    expect(find.text('circa 50° percentile'), findsNothing);
    await app.finish(tester);
  });

  testWidgets('senza sesso: niente curve né percentile, con spiegazione', (
    tester,
  ) async {
    await openCrescita(tester, sex: null, weightGrams: 4200);
    expect(find.textContaining('Indica il sesso nel profilo'), findsOneWidget);

    await tester.tap(find.text('4,20 kg'));
    await tester.pumpAndSettle();
    expect(
      find.text('Percentile non disponibile: manca il sesso nel profilo.'),
      findsOneWidget,
    );
    await app.finish(tester);
  });

  testWidgets('ogni misura ha il suo grafico', (tester) async {
    await openCrescita(tester, weightGrams: 4200);
    await tester.tap(find.text('Lunghezza'));
    await app.settle(tester);
    expect(find.text('4,20 kg'), findsNothing);
    expect(
      find.text('Nessuna misura di questo tipo. Basta registrarne una.'),
      findsOneWidget,
    );
    await app.finish(tester);
  });

  testWidgets('toccare il punto sul grafico apre il dettaglio', (tester) async {
    await openCrescita(tester, weightGrams: 3346);
    // Asse x a sinistra: 36 px di etichette + 16 px del nome dell'asse.
    // La misura è a 0 mesi, quindi sul bordo sinistro dell'area del grafico.
    final chart = tester.getRect(find.byType(GrowthChart));
    await tester.tapAt(Offset(chart.left + 52 + 2, chart.center.dy));
    await tester.pumpAndSettle();
    expect(find.text('circa 50° percentile'), findsOneWidget);
    await app.finish(tester);
  });
}

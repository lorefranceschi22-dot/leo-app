import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:leo/main.dart';

void main() {
  testWidgets('la navigazione mostra le quattro sezioni e cambia schermata', (
    tester,
  ) async {
    await tester.pumpWidget(LeoApp());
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
  });
}

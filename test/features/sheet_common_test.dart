import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:leo/features/diario/sheets/sheet_common.dart';
import 'package:material_ui/material_ui.dart';

/// Pulsante che "salva" con un'operazione lenta, come il database del
/// browser (che risponde da un worker, non subito).
class _SlowSave extends StatefulWidget {
  const _SlowSave(this.action);
  final Future<void> Function() action;

  @override
  State<_SlowSave> createState() => _SlowSaveState();
}

class _SlowSaveState extends State<_SlowSave> with SingleSubmit<_SlowSave> {
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: FilledButton(
        // L'errore qui si ignora: interessa solo che il pulsante si sblocchi.
        onPressed: () => submitOnce(widget.action).catchError((_) {}),
        child: const Text('Salva'),
      ),
    ),
  );
}

void main() {
  testWidgets('i tocchi durante un salvataggio in corso sono ignorati', (
    tester,
  ) async {
    var calls = 0;
    var pending = Completer<void>();
    await tester.pumpWidget(
      _SlowSave(() {
        calls++;
        return pending.future;
      }),
    );

    await tester.tap(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    expect(calls, 1);

    // Finito il salvataggio, il pulsante torna utilizzabile.
    pending.complete();
    await tester.pump();
    pending = Completer<void>()..complete();
    await tester.tap(find.text('Salva'));
    await tester.pump();
    expect(calls, 2);
  });

  testWidgets('dopo un errore il pulsante resta utilizzabile', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _SlowSave(() async {
        calls++;
        throw StateError('salvataggio fallito');
      }),
    );

    await tester.tap(find.text('Salva'));
    await tester.pump();
    await tester.tap(find.text('Salva'));
    await tester.pump();
    expect(calls, 2);
  });
}

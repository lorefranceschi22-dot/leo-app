import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:leo/features/export/backup_screen.dart';
import 'package:leo/features/export/file_output.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Al posto del download: ricorda cosa è stato salvato e cosa "scegliere".
class FakeFileIo extends FileIo {
  final saved = <String, Uint8List>{};
  Uint8List? toPick;

  @override
  Future<void> save(
    String name,
    String ext,
    Uint8List bytes, {
    String? mime,
  }) async => saved['$name.$ext'] = bytes;

  @override
  Future<Uint8List?> pick(String ext) async => toPick;
}

void main() {
  late TestApp app;
  late FakeFileIo files;

  setUpAll(TestApp.setUpAll);
  setUp(() {
    app = TestApp();
    files = FakeFileIo();
    FileIo.current = files;
    BackupScreen.iterationsForTests = 1000;
  });
  tearDown(() {
    FileIo.current = const FileIo();
    BackupScreen.iterationsForTests = null;
  });

  Future<void> openProfilo(WidgetTester tester) async {
    await tester.runAsync(
      () => app.repo.addChild(name: 'Sofia', birthDate: '2026-08-18'),
    );
    await app.start(tester);
    await tester.tap(nav('Profilo'));
    await app.settle(tester);
  }

  /// PDF e cifratura girano davvero: lascio loro tempo reale finché
  /// compare [until].
  Future<void> busyWork(WidgetTester tester, Finder until) async {
    for (var i = 0; i < 40 && until.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await app.settle(tester);
  }

  testWidgets('PDF per il pediatra con le domande', (tester) async {
    await openProfilo(tester);
    await tester.tap(find.text('Esporta per il pediatra'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Domande per il pediatra'),
      'Vitamina D?\n\nSvezzamento?',
    );
    await tester.tap(find.text('Crea PDF'));
    await busyWork(tester, find.textContaining('PDF creato'));

    expect(files.saved, hasLength(1));
    final name = files.saved.keys.single;
    expect(name, startsWith('LEO_Sofia_'));
    expect(name, endsWith('.pdf'));
    expect(ascii.decode(files.saved.values.single.sublist(0, 5)), '%PDF-');
    expect(find.textContaining('PDF creato'), findsOneWidget);
    await app.finish(tester);
  });

  testWidgets('backup con password, poi ripristino', (tester) async {
    await openProfilo(tester);
    await tester.tap(find.text('Backup e ripristino'));
    await tester.pumpAndSettle();

    // Password troppo corta o diversa: il dialogo non si chiude.
    await tester.tap(find.text('Crea backup'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'corta');
    await tester.enterText(fields.at(1), 'corta');
    await tester.tap(find.widgetWithText(FilledButton, 'Crea backup').last);
    await tester.pumpAndSettle();
    expect(find.text('Almeno 8 caratteri'), findsOneWidget);

    await tester.enterText(fields.at(0), 'nanna-e-latte');
    await tester.enterText(fields.at(1), 'nanna-e-latt');
    await tester.tap(find.widgetWithText(FilledButton, 'Crea backup').last);
    await tester.pumpAndSettle();
    expect(find.text('Le password non coincidono'), findsOneWidget);

    await tester.enterText(fields.at(1), 'nanna-e-latte');
    await tester.tap(find.widgetWithText(FilledButton, 'Crea backup').last);
    await busyWork(tester, find.textContaining('Backup salvato'));
    expect(files.saved.keys.single, endsWith('.leo'));
    expect(find.textContaining('Backup salvato'), findsOneWidget);

    // Password sbagliata.
    files.toPick = files.saved.values.single;
    await tester.tap(find.text('Ripristina da file'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'sbagliata!');
    await tester.tap(
      find.widgetWithText(FilledButton, 'Ripristina da file').last,
    );
    await busyWork(tester, find.text('Password errata.'));
    expect(find.text('Password errata.'), findsOneWidget);

    // Password giusta: stesso database, niente da aggiungere.
    await tester.tap(find.text('Ripristina da file'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'nanna-e-latte');
    await tester.tap(
      find.widgetWithText(FilledButton, 'Ripristina da file').last,
    );
    await busyWork(tester, find.textContaining('Ripristino completato'));
    expect(
      find.text('Ripristino completato: 0 voci nuove, 0 aggiornate.'),
      findsOneWidget,
    );
    await app.finish(tester);
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:leo/data/database.dart';
import 'package:leo/domain/event_details.dart';
import 'package:leo/features/diario/diary_format.dart';
import 'package:leo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late DiaryText text;
  final t = DateTime(2026, 11, 30, 10);

  setUpAll(() async {
    await initializeDateFormatting('it');
    text = DiaryText(lookupAppLocalizations(const Locale('it')));
  });

  DiaryEvent ev(EventType type, {Map<String, Object?>? d, String? note}) =>
      DiaryEvent(
        id: 'e',
        childId: 'c',
        type: type,
        startAt: t,
        endAt: t.add(const Duration(minutes: 12)),
        details: d == null ? null : jsonEncode(d),
        note: note,
        source: EntrySource.manual,
        createdAt: t,
        updatedAt: t,
      );

  test('allattamento: solo i lati usati', () {
    final one = ev(
      EventType.breastfeeding,
      d: FeedingDetails.manual(leftMinutes: 0, rightMinutes: 12).toJson(),
    );
    expect(text.detail(one, t), 'DX 12 min');
    final both = ev(
      EventType.breastfeeding,
      d: FeedingDetails.manual(leftMinutes: 8, rightMinutes: 4).toJson(),
    );
    expect(text.detail(both, t), 'SX 8 min · DX 4 min');
    // Pochi secondi sull'altro lato (cambio per sbaglio): non si mostra.
    final quick = ev(
      EventType.breastfeeding,
      d: const FeedingDetails(leftSeconds: 70, rightSeconds: 3).toJson(),
    );
    expect(text.detail(quick, t), 'SX 1 min');
  });

  test('le note aggiunte hanno l’etichetta, le note libere no', () {
    expect(
      text.detail(
        ev(EventType.diaper, d: {'pee': true, 'poo': false}, note: 'arrossato'),
        t,
      ),
      'Pipì · Nota: arrossato',
    );
    expect(
      text.detail(ev(EventType.note, note: 'Primo sorriso'), t),
      'Primo sorriso',
    );
  });
}

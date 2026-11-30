import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:leo/data/database.dart';
import 'package:leo/domain/event_details.dart';
import 'package:leo/domain/who/growth_standard.dart';
import 'package:leo/features/export/visit_report.dart';
import 'package:leo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  final now = DateTime(2026, 11, 30, 21);
  var n = 0;

  setUpAll(() => initializeDateFormatting('it'));

  final child = Child(
    id: 'c',
    name: 'Sofia',
    birthDate: '2026-08-18',
    sex: Sex.female,
    gestationWeeks: 39,
    gestationDays: 2,
    createdAt: now,
    updatedAt: now,
  );

  DiaryEvent ev(
    EventType type,
    DateTime start, {
    DateTime? end,
    Map<String, Object?>? d,
    String? note,
  }) => DiaryEvent(
    id: '${n++}',
    childId: 'c',
    type: type,
    startAt: start,
    endAt: end,
    details: d == null ? null : jsonEncode(d),
    note: note,
    source: EntrySource.manual,
    createdAt: start,
    updatedAt: start,
  );

  Measurement m(DateTime at, {int? g, int? len}) => Measurement(
    id: '${n++}',
    childId: 'c',
    measuredAt: at,
    weightGrams: g,
    lengthMm: len,
    source: EntrySource.manual,
    createdAt: at,
    updatedAt: at,
  );

  VisitReport report() => VisitReport(
    child: child,
    from: DateTime(2026, 11, 28),
    to: DateTime(2026, 11, 30),
    generatedAt: now,
    questions: ['Quando iniziare lo svezzamento?', 'Vitamina D fino a quando?'],
    events: [
      ev(
        EventType.breastfeeding,
        DateTime(2026, 11, 28, 8),
        end: DateTime(2026, 11, 28, 8, 15),
        d: FeedingDetails.manual(leftMinutes: 10, rightMinutes: 5).toJson(),
      ),
      ev(
        EventType.bottle,
        DateTime(2026, 11, 29, 12),
        d: const BottleDetails(ml: 120).toJson(),
      ),
      ev(
        EventType.sleep,
        DateTime(2026, 11, 29, 22),
        end: DateTime(2026, 11, 30, 6),
      ),
      ev(
        EventType.other,
        DateTime(2026, 11, 30, 9),
        d: const OtherDetails(
          kind: OtherKind.temperature,
          celsius: 37.6,
        ).toJson(),
      ),
      ev(
        EventType.diaper,
        DateTime(2026, 11, 30, 10),
        d: {'pee': true, 'poo': false},
        note: 'arrossato',
      ),
    ],
    measurements: [
      m(DateTime(2026, 8, 18, 10), g: 3200, len: 491),
      m(DateTime(2026, 10, 1, 10), g: 4700),
      m(DateTime(2026, 11, 29, 10), g: 6100, len: 610),
    ],
  );

  test('giorni del periodo e riepiloghi (sonno diviso a mezzanotte)', () {
    final r = report();
    expect(r.days, [
      DateTime(2026, 11, 28),
      DateTime(2026, 11, 29),
      DateTime(2026, 11, 30),
    ]);
    expect(r.summaryOf(DateTime(2026, 11, 28)).feeds, 1);
    expect(r.summaryOf(DateTime(2026, 11, 29)).bottleMl, 120);
    expect(r.summaryOf(DateTime(2026, 11, 29)).sleep, const Duration(hours: 2));
    expect(r.summaryOf(DateTime(2026, 11, 30)).sleep, const Duration(hours: 6));
    expect(r.summaryOf(DateTime(2026, 11, 30)).diapers, 1);
  });

  test('misure: solo quelle del periodo in tabella, tutte nelle curve', () {
    final r = report();
    expect(r.periodMeasurements, hasLength(1));
    expect(r.chartMeasurements, hasLength(3));
  });

  test('note: temperatura e pannolino con nota', () {
    expect(report().notes.map((e) => e.type), [
      EventType.other,
      EventType.diaper,
    ]);
  });

  test('percentile della misura come nell’app', () {
    final r = report();
    final p = r.percentile(r.periodMeasurements.single, GrowthIndicator.weight);
    expect(p, isNotNull);
    expect(p, inInclusiveRange(1, 99));
    expect(
      r.percentile(r.periodMeasurements.single, GrowthIndicator.head),
      isNull,
    );
  });

  test('il PDF si genera (e si può salvare per controllarlo)', () async {
    final l = lookupAppLocalizations(const Locale('it'));
    pw.Font font(String f) => pw.Font.ttf(
      File('assets/fonts/$f').readAsBytesSync().buffer.asByteData(),
    );
    final bytes = await VisitReportPdf(
      l,
      regular: font('Inter-Regular.ttf'),
      bold: font('Inter-SemiBold.ttf'),
    ).build(report());
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(bytes.length, greaterThan(10000));
    final out = Platform.environment['LEO_PDF_OUT'];
    if (out != null) File(out).writeAsBytesSync(bytes);
  });
}

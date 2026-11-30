import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/database.dart';
import '../../data/leo_repository.dart';
import '../../domain/child_age.dart';
import '../../domain/event_details.dart';
import '../../domain/who/growth_series.dart';
import '../../domain/who/growth_standard.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/age_text.dart';
import '../diario/diary_format.dart';

/// Contenuto del PDF per la visita, separato dal disegno per poterlo
/// verificare nei test.
class VisitReport {
  VisitReport({
    required this.child,
    required this.from,
    required this.to,
    required this.events,
    required this.measurements,
    required this.questions,
    required this.generatedAt,
  });

  final Child child;
  final DateTime from;
  final DateTime to;

  /// Eventi che toccano il periodo.
  final List<DiaryEvent> events;

  /// Tutte le misure del bambino (le curve mostrano anche quelle precedenti).
  final List<Measurement> measurements;
  final List<String> questions;
  final DateTime generatedAt;

  List<DateTime> get days => [
    for (
      var d = DateTime(from.year, from.month, from.day);
      !d.isAfter(to);
      d = DateTime(d.year, d.month, d.day + 1)
    )
      d,
  ];

  DaySummary summaryOf(DateTime day) {
    final start = day, end = DateTime(day.year, day.month, day.day + 1);
    final touching = events.where(
      (e) =>
          e.startAt.isBefore(end) &&
          (!e.startAt.isBefore(start) ||
              (e.endAt != null && !e.endAt!.isBefore(start))),
    );
    return DaySummary.of(
      touching.toList(),
      day,
      generatedAt,
      LeoRepository.decodeDetails,
    );
  }

  bool _inPeriod(DateTime t) =>
      !t.isBefore(DateTime(from.year, from.month, from.day)) &&
      t.isBefore(DateTime(to.year, to.month, to.day + 1));

  List<Measurement> get periodMeasurements =>
      measurements.where((m) => _inPeriod(m.measuredAt)).toList()
        ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

  /// Misure fino alla fine del periodo, per le curve.
  List<Measurement> get chartMeasurements => measurements
      .where(
        (m) => m.measuredAt.isBefore(DateTime(to.year, to.month, to.day + 1)),
      )
      .toList();

  /// Voci "Altro", note libere e qualsiasi evento con una nota.
  List<DiaryEvent> get notes =>
      events
          .where(
            (e) =>
                _inPeriod(e.startAt) &&
                (e.type == EventType.other ||
                    e.type == EventType.note ||
                    e.note != null),
          )
          .toList()
        ..sort((a, b) => a.startAt.compareTo(b.startAt));

  /// Percentile OMS di una misura, o null se non calcolabile.
  double? percentile(Measurement m, GrowthIndicator ind) {
    final s = GrowthSeries.of(child, [m], ind);
    return s.points.isEmpty ? null : s.points.single.percentile;
  }
}

/// Disegna il PDF (A4) del [VisitReport].
class VisitReportPdf {
  VisitReportPdf(this.l, {required this.regular, required this.bold});

  final AppLocalizations l;
  final pw.Font regular;
  final pw.Font bold;

  static const _navy = PdfColor.fromInt(0xFF0B1F3A);
  static const _grey = PdfColor.fromInt(0xFF5B6B82);
  static const _line = PdfColor.fromInt(0xFFE2E8F0);
  static const _coral = PdfColor.fromInt(0xFFFF8A6A);
  static final _date = DateFormat('d/M/y', 'it');
  static final _day = DateFormat('EEE d/M', 'it');
  static final _dateTime = DateFormat('d/M HH:mm', 'it');
  static final _n2 = NumberFormat('0.00', 'it');
  static final _n1 = NumberFormat('0.0', 'it');

  Future<Uint8List> build(VisitReport r) async {
    final text = DiaryText(l);
    final labels = AgeLabels(l);
    final c = r.child;
    final doc = pw.Document(
      title: '${l.reportTitle} – ${c.name}',
      author: 'LEO',
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );

    final birth = parseYmd(c.birthDate);
    final age = ageBetween(birth, r.to);
    final corrected = labels.corrected(c, r.to);
    final sex = switch (c.sex) {
      Sex.female => l.reportSexFemale,
      Sex.male => l.reportSexMale,
      null => l.reportSexUnset,
    };

    pw.Widget h2(String s) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
      child: pw.Text(
        s,
        style: pw.TextStyle(font: bold, fontSize: 13, color: _navy),
      ),
    );
    final small = const pw.TextStyle(fontSize: 9, color: _grey);

    String pct(double? p) {
      if (p == null) return '—';
      if (p < 1) return l.pctBelow1;
      if (p > 99) return l.pctAbove99;
      return l.pctValue(p.round());
    }

    final measures = r.periodMeasurements;
    final notes = r.notes;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 40),
        footer: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Divider(color: _line),
            pw.Text(
              l.reportFooter(
                DateFormat('d/M/y HH:mm', 'it').format(r.generatedAt),
                WhoStandard.source,
              ),
              style: small,
            ),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                l.reportPage(ctx.pageNumber, ctx.pagesCount),
                style: small,
              ),
            ),
          ],
        ),
        build: (ctx) => [
          pw.Text(
            l.reportTitle,
            style: pw.TextStyle(font: bold, fontSize: 18, color: _navy),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            c.name,
            style: pw.TextStyle(font: bold, fontSize: 14, color: _navy),
          ),
          pw.Text(
            [
              l.reportBorn(_date.format(birth)),
              sex,
              if (age != null) l.ageAt(labels.age(age)),
              ?corrected,
            ].join(' · '),
          ),
          if (c.gestationWeeks != null)
            pw.Text(l.reportGestation(c.gestationWeeks!, c.gestationDays ?? 0)),
          pw.Text(l.reportPeriod(_date.format(r.from), _date.format(r.to))),

          if (r.questions.isNotEmpty) ...[
            h2(l.reportQuestions),
            for (final q in r.questions) pw.Bullet(text: q),
          ],

          h2(l.reportDays),
          pw.TableHelper.fromTextArray(
            headers: [
              l.reportColDay,
              l.reportColFeeds,
              l.reportColBottles,
              l.reportColSleep,
              l.reportColDiapers,
            ],
            data: [
              for (final d in r.days)
                () {
                  final s = r.summaryOf(d);
                  return [
                    _day.format(d),
                    s.feeds == 0
                        ? '0'
                        : '${s.feeds} (${text.duration(s.feedingTime)})',
                    s.bottles == 0 ? '0' : '${s.bottles} (${s.bottleMl})',
                    text.duration(s.sleep),
                    '${s.diapers}',
                  ];
                }(),
            ],
            headerStyle: pw.TextStyle(font: bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFEEF2F7),
            ),
            border: pw.TableBorder.all(color: _line, width: .5),
            cellAlignment: pw.Alignment.centerLeft,
          ),

          h2(l.reportMeasures),
          if (measures.isEmpty)
            pw.Text(l.reportNoMeasures, style: small)
          else
            pw.TableHelper.fromTextArray(
              headers: [
                l.reportColDate,
                l.reportColAge,
                l.reportColWeight,
                l.reportColPct,
                l.reportColLength,
                l.reportColPct,
                l.reportColHead,
                l.reportColPct,
              ],
              data: [
                for (final m in measures)
                  [
                    _date.format(m.measuredAt),
                    () {
                      final a = ageBetween(birth, m.measuredAt);
                      return a == null ? '' : labels.age(a);
                    }(),
                    m.weightGrams == null
                        ? '—'
                        : _n2.format(m.weightGrams! / 1000),
                    m.weightGrams == null
                        ? '—'
                        : pct(r.percentile(m, GrowthIndicator.weight)),
                    m.lengthMm == null ? '—' : _n1.format(m.lengthMm! / 10),
                    m.lengthMm == null
                        ? '—'
                        : pct(r.percentile(m, GrowthIndicator.length)),
                    m.headCircumferenceMm == null
                        ? '—'
                        : _n1.format(m.headCircumferenceMm! / 10),
                    m.headCircumferenceMm == null
                        ? '—'
                        : pct(r.percentile(m, GrowthIndicator.head)),
                  ],
              ],
              headerStyle: pw.TextStyle(font: bold, fontSize: 8),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFFEEF2F7),
              ),
              border: pw.TableBorder.all(color: _line, width: .5),
            ),

          if (c.sex != null && r.chartMeasurements.isNotEmpty) ...[
            h2(l.reportCharts(_date.format(r.to))),
            pw.Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final ind in GrowthIndicator.values)
                  if (GrowthSeries.of(
                    c,
                    r.chartMeasurements,
                    ind,
                  ).points.any((p) => p.onCurve))
                    _chart(
                      GrowthSeries.of(c, r.chartMeasurements, ind),
                      ind,
                      c.sex!,
                    ),
              ],
            ),
          ],

          h2(l.reportNotes),
          if (notes.isEmpty)
            pw.Text(l.reportNoNotes, style: small)
          else
            for (final e in notes)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text(
                  '${_dateTime.format(e.startAt)}  ${text.title(e)}'
                  '${text.detail(e, r.generatedAt).isEmpty ? '' : ': ${text.detail(e, r.generatedAt)}'}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _chart(GrowthSeries s, GrowthIndicator ind, Sex sex) {
    final title = switch (ind) {
      GrowthIndicator.weight => l.reportColWeight,
      GrowthIndicator.length => l.reportColLength,
      GrowthIndicator.head => l.reportColHead,
    };
    final pts = s.points.where((p) => p.onCurve).toList();
    final lastDay = pts.map((p) => p.ageDays!).reduce((a, b) => a > b ? a : b);
    final maxMonths = ((daysToMonths(lastDay)).ceil() + 2).clamp(3, 24);
    final maxDay = (maxMonths * 30.4375).round().clamp(0, WhoStandard.maxDay);

    List<pw.PointChartValue> line(int centile) => [
      for (var d = 0; d <= maxDay; d += 7)
        pw.PointChartValue(
          daysToMonths(d),
          WhoStandard.lms(
            ind,
            sex,
            d,
          )!.valueAt(WhoStandard.zOfCentile(centile)),
        ),
    ];
    final lines = {for (final c in WhoStandard.centiles) c: line(c)};
    final ys = [
      ...lines.values.expand((l) => l.map((v) => v.y)),
      ...pts.map((p) => p.value),
    ];
    final minY = ys.reduce((a, b) => a < b ? a : b).floorToDouble();
    final maxY = ys.reduce((a, b) => a > b ? a : b).ceilToDouble();
    final step = (maxY - minY) <= 8 ? 1 : ((maxY - minY) <= 20 ? 2 : 5);
    final yTicks = <double>[
      for (var y = minY - (minY % step); y <= maxY + step; y += step) y,
    ];
    final xStep = maxMonths <= 6 ? 1 : 3;

    return pw.Container(
      width: 250,
      height: 190,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(font: bold, fontSize: 9)),
          pw.Expanded(
            child: pw.Chart(
              grid: pw.CartesianGrid(
                xAxis: pw.FixedAxis(
                  [for (var m = 0; m <= maxMonths; m += xStep) m],
                  textStyle: const pw.TextStyle(fontSize: 7),
                  divisions: true,
                  divisionsColor: _line,
                ),
                yAxis: pw.FixedAxis(
                  yTicks,
                  format: (v) => v.toStringAsFixed(0),
                  textStyle: const pw.TextStyle(fontSize: 7),
                  divisions: true,
                  divisionsColor: _line,
                ),
              ),
              datasets: [
                for (final c in WhoStandard.centiles)
                  pw.LineDataSet(
                    data: lines[c]!,
                    drawPoints: false,
                    isCurved: true,
                    lineWidth: c == 50 ? 1.2 : .7,
                    color: c == 50
                        ? const PdfColor.fromInt(0xFF00756B)
                        : const PdfColor.fromInt(0xFFA78BFA),
                  ),
                pw.LineDataSet(
                  data: [
                    for (final p in pts)
                      pw.PointChartValue(daysToMonths(p.ageDays!), p.value),
                  ],
                  drawLine: false,
                  pointSize: 3,
                  color: _coral,
                ),
              ],
            ),
          ),
          pw.Text(l.crescitaAxisMonths, style: const pw.TextStyle(fontSize: 7)),
        ],
      ),
    );
  }
}

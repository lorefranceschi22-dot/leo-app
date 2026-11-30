import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:leo/domain/who/growth_series.dart';
import 'package:leo/domain/who/growth_standard.dart';

void main() {
  final now = DateTime(2026, 11, 30);
  var n = 0;

  Child child({Sex? sex = Sex.male, int? weeks, int? days}) => Child(
    id: 'c',
    name: 'Leo',
    birthDate: '2026-08-01',
    sex: sex,
    gestationWeeks: weeks,
    gestationDays: days,
    createdAt: now,
    updatedAt: now,
  );

  Measurement m(DateTime at, {int? g, int? lenMm, int? headMm}) => Measurement(
    id: '${n++}',
    childId: 'c',
    measuredAt: at,
    weightGrams: g,
    lengthMm: lenMm,
    headCircumferenceMm: headMm,
    source: EntrySource.manual,
    createdAt: at,
    updatedAt: at,
  );

  test('ogni misura va solo nel suo grafico', () {
    final list = [
      m(DateTime(2026, 8, 1, 10), g: 3346),
      m(DateTime(2026, 9, 1, 10), lenMm: 540),
    ];
    final w = GrowthSeries.of(child(), list, GrowthIndicator.weight);
    final l = GrowthSeries.of(child(), list, GrowthIndicator.length);
    expect(w.points, hasLength(1));
    expect(l.points, hasLength(1));
    expect(l.points.single.value, 54.0);
  });

  test('a termine: età dalla nascita e percentile della mediana = 50', () {
    final s = GrowthSeries.of(child(), [
      m(DateTime(2026, 8, 1, 10), g: 3346),
    ], GrowthIndicator.weight);
    final p = s.points.single;
    expect(p.ageDays, 0);
    expect(p.onCurve, isTrue);
    expect(p.percentile, closeTo(50, 0.5));
    expect(s.usesCorrectedAge, isFalse);
  });

  test(
    'pretermine 32 settimane: età corretta, prima del termine fuori curva',
    () {
      final c = child(weeks: 32, days: 0); // termine previsto 26 settembre
      final s = GrowthSeries.of(c, [
        m(DateTime(2026, 9, 1), g: 2100),
        m(DateTime(2026, 10, 26), g: 4400),
      ], GrowthIndicator.weight);
      expect(s.usesCorrectedAge, isTrue);
      expect(s.points.first.ageDays, isNull);
      expect(s.points.first.onCurve, isFalse);
      expect(s.points.first.percentile, isNull);
      expect(s.anyBeforeTerm, isTrue);
      expect(s.points.last.ageDays, 30);
      expect(s.points.last.percentile, isNotNull);
    },
  );

  test('senza sesso: punti sul grafico ma nessun percentile', () {
    final s = GrowthSeries.of(child(sex: null), [
      m(DateTime(2026, 9, 1), g: 4500),
    ], GrowthIndicator.weight);
    expect(s.hasSex, isFalse);
    expect(s.points.single.onCurve, isTrue);
    expect(s.points.single.percentile, isNull);
  });

  test('oltre i 24 mesi nessun confronto', () {
    final s = GrowthSeries.of(child(), [
      m(DateTime(2028, 9, 1), g: 13000),
    ], GrowthIndicator.weight);
    expect(s.points.single.onCurve, isFalse);
    expect(s.anyBeyondStandard, isTrue);
  });
}

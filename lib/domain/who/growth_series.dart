import '../../data/database.dart';
import '../child_age.dart';
import 'growth_standard.dart';

/// Una misura pronta per il grafico.
class GrowthPoint {
  const GrowthPoint({
    required this.measurement,
    required this.value,
    required this.ageDays,
    required this.onCurve,
    this.percentile,
  });

  final Measurement measurement;

  /// Valore in kg (peso) o cm.
  final double value;

  /// Età usata per il confronto: corretta per i pretermine, null se la
  /// misura è prima del termine previsto.
  final int? ageDays;

  /// Vero se la misura si può confrontare con le curve OMS.
  final bool onCurve;

  /// Percentile OMS (0-100), solo se [onCurve] e il sesso è noto.
  final double? percentile;
}

/// Misure di un indicatore per un bambino, con età e percentile OMS.
class GrowthSeries {
  GrowthSeries._(this.points, this.usesCorrectedAge, this.hasSex);

  final List<GrowthPoint> points;
  final bool usesCorrectedAge;
  final bool hasSex;

  bool get anyBeforeTerm => points.any((p) => p.ageDays == null);
  bool get anyBeyondStandard =>
      points.any((p) => p.ageDays != null && p.ageDays! > WhoStandard.maxDay);

  static double? valueOf(Measurement m, GrowthIndicator ind) => switch (ind) {
    GrowthIndicator.weight =>
      m.weightGrams == null ? null : m.weightGrams! / 1000,
    GrowthIndicator.length => m.lengthMm == null ? null : m.lengthMm! / 10,
    GrowthIndicator.head =>
      m.headCircumferenceMm == null ? null : m.headCircumferenceMm! / 10,
  };

  factory GrowthSeries.of(
    Child child,
    List<Measurement> measurements,
    GrowthIndicator ind,
  ) {
    final birth = parseYmd(child.birthDate);
    final preterm = isPreterm(child.gestationWeeks, child.gestationDays);
    // Per i pretermine l'età parte dalla data del termine (età corretta).
    final origin = preterm
        ? termDate(birth, child.gestationWeeks, child.gestationDays)!
        : birth;
    final points = <GrowthPoint>[];
    for (final m in measurements) {
      final v = valueOf(m, ind);
      if (v == null) continue; // ogni misura alimenta solo il suo grafico
      final days = dateOnly(m.measuredAt).difference(origin).inDays;
      final age = days < 0 ? null : days;
      final onCurve = age != null && age <= WhoStandard.maxDay;
      double? pct;
      if (onCurve && child.sex != null) {
        final z = WhoStandard.zScore(ind, child.sex!, age, v);
        if (z != null) pct = WhoStandard.percentileOf(z);
      }
      points.add(
        GrowthPoint(
          measurement: m,
          value: v,
          ageDays: age,
          onCurve: onCurve,
          percentile: pct,
        ),
      );
    }
    points.sort(
      (a, b) => a.measurement.measuredAt.compareTo(b.measurement.measuredAt),
    );
    return GrowthSeries._(points, preterm, child.sex != null);
  }
}

/// Mesi (decimali) per l'asse del grafico: 1 mese = 30,4375 giorni (OMS).
double daysToMonths(num days) => days / 30.4375;

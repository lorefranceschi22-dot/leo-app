import 'dart:math' as math;

import '../../data/database.dart';
import 'who_lms_data.dart';

/// Misure confrontabili con gli standard OMS 0-24 mesi.
enum GrowthIndicator { weight, length, head }

/// Parametri LMS dell'OMS per un giorno di età (metodo Box-Cox).
class Lms {
  const Lms(this.l, this.m, this.s);
  final double l;
  final double m;
  final double s;

  /// Valore della misura corrispondente allo z-score [z].
  double valueAt(double z) => l == 0
      ? m * math.exp(s * z)
      : m * math.pow(1 + l * s * z, 1 / l).toDouble();
}

/// Standard di crescita OMS (2006), 0-730 giorni.
///
/// Calcoli come da documentazione OMS ("WHO Child Growth Standards:
/// methods and development", cap. "Computation of centiles and z-scores"),
/// inclusa la correzione oltre ±3 DS per il peso.
abstract final class WhoStandard {
  static const maxDay = 730;

  /// Fonte da mostrare accanto ai grafici.
  static const source = 'OMS, Child Growth Standards (2006)';

  /// Linee dei percentili OMS: P3, P15, P50, P85, P97.
  static const centiles = [3, 15, 50, 85, 97];

  static Lms? lms(GrowthIndicator ind, Sex sex, int ageDays) {
    if (ageDays < 0 || ageDays > maxDay) return null;
    final (l, m, s) = _tables(ind, sex);
    return Lms(l[ageDays], m[ageDays], s[ageDays]);
  }

  /// z-score di [value] (kg o cm) per età in giorni; null fuori 0-730.
  static double? zScore(
    GrowthIndicator ind,
    Sex sex,
    int ageDays,
    double value,
  ) {
    final p = lms(ind, sex, ageDays);
    if (p == null || value <= 0) return null;
    final z = p.l == 0
        ? math.log(value / p.m) / p.s
        : (math.pow(value / p.m, p.l) - 1) / (p.l * p.s);
    // Il peso ha una distribuzione asimmetrica: oltre ±3 DS l'OMS usa
    // la distanza tra 2 e 3 DS come unità, per non comprimere le code.
    if (ind != GrowthIndicator.weight || z.abs() <= 3) return z.toDouble();
    if (z > 3) {
      final sd3 = p.valueAt(3), sd2 = p.valueAt(2);
      return 3 + (value - sd3) / (sd3 - sd2);
    }
    final sd3 = p.valueAt(-3), sd2 = p.valueAt(-2);
    return -3 + (value - sd3) / (sd2 - sd3);
  }

  /// Percentile (0-100) corrispondente a uno z-score.
  static double percentileOf(double z) => 100 * _normalCdf(z);

  /// z-score corrispondente a un percentile (per disegnare le linee).
  static double zOfCentile(int centile) => switch (centile) {
    3 => -1.880794,
    15 => -1.036433,
    50 => 0,
    85 => 1.036433,
    97 => 1.880794,
    _ => throw ArgumentError('Percentile non previsto: $centile'),
  };

  static (List<double>, List<double>, List<double>) _tables(
    GrowthIndicator ind,
    Sex sex,
  ) {
    final boy = sex == Sex.male;
    return switch (ind) {
      GrowthIndicator.weight =>
        boy
            ? (whoWeightBoysL, whoWeightBoysM, whoWeightBoysS)
            : (whoWeightGirlsL, whoWeightGirlsM, whoWeightGirlsS),
      GrowthIndicator.length =>
        boy
            ? (whoLengthBoysL, whoLengthBoysM, whoLengthBoysS)
            : (whoLengthGirlsL, whoLengthGirlsM, whoLengthGirlsS),
      GrowthIndicator.head =>
        boy
            ? (whoHeadBoysL, whoHeadBoysM, whoHeadBoysS)
            : (whoHeadGirlsL, whoHeadGirlsM, whoHeadGirlsS),
    };
  }

  /// Funzione di ripartizione normale (Abramowitz-Stegun 26.2.17,
  /// errore < 7,5e-8).
  static double _normalCdf(double z) {
    if (z < 0) return 1 - _normalCdf(-z);
    const p = 0.2316419;
    const b = [0.319381530, -0.356563782, 1.781477937, -1.821255978];
    const b5 = 1.330274429;
    final t = 1 / (1 + p * z);
    final poly = t * (b[0] + t * (b[1] + t * (b[2] + t * (b[3] + t * b5))));
    final pdf = math.exp(-z * z / 2) / math.sqrt(2 * math.pi);
    return 1 - pdf * poly;
  }
}

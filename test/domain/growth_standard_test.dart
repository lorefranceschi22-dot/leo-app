import 'package:flutter_test/flutter_test.dart';
import 'package:leo/data/database.dart';
import 'package:leo/domain/who/growth_standard.dart';

void main() {
  double centile(GrowthIndicator i, Sex s, int day, int c) =>
      WhoStandard.lms(i, s, day)!.valueAt(WhoStandard.zOfCentile(c));

  // Valori di controllo dalle tabelle OMS dei percentili pubblicate dal CDC
  // (https://www.cdc.gov/growthcharts/who-data-files.htm), mensili: il
  // mese 12 corrisponde al giorno 365,25 e il 24 al 730,5, da cui la
  // tolleranza di qualche centesimo rispetto ai valori giornalieri.
  const z5 = -1.644854, z95 = 1.644854;
  double at(GrowthIndicator i, Sex s, int day, double z) =>
      WhoStandard.lms(i, s, day)!.valueAt(z);

  group('valori delle tabelle OMS', () {
    test('peso maschi: P5 / P50 / P95 a 0, 12 e 24 mesi', () {
      const w = GrowthIndicator.weight, m = Sex.male;
      expect(at(w, m, 0, z5), closeTo(2.603994, 0.001));
      expect(at(w, m, 0, 0), closeTo(3.3464, 0.0001));
      expect(at(w, m, 0, z95), closeTo(4.214527, 0.001));
      expect(at(w, m, 365, 0), closeTo(9.6479, 0.01));
      expect(at(w, m, 730, z95), closeTo(14.66753, 0.03));
    });

    test('peso femmine: P5 / P95 alla nascita e a 12 mesi', () {
      const w = GrowthIndicator.weight, f = Sex.female;
      expect(at(w, f, 0, z5), closeTo(2.532145, 0.001));
      expect(at(w, f, 0, z95), closeTo(4.040959, 0.001));
      expect(at(w, f, 365, z5), closeTo(7.342376, 0.01));
    });

    test('lunghezza femmine: P5 / P50 / P95', () {
      const l = GrowthIndicator.length, f = Sex.female;
      expect(at(l, f, 0, z5), closeTo(46.08383, 0.001));
      expect(at(l, f, 365, 0), closeTo(74.015, 0.03));
      expect(at(l, f, 730, z95), closeTo(91.72283, 0.05));
    });

    test('circonferenza cranica maschi: P5 / P50 / P95', () {
      const h = GrowthIndicator.head, m = Sex.male;
      expect(at(h, m, 0, z5), closeTo(32.37241, 0.001));
      expect(at(h, m, 0, 0), closeTo(34.4618, 0.0001));
      expect(at(h, m, 730, z95), closeTo(50.49043, 0.03));
    });

    test('le linee P3 / P97 usate nei grafici', () {
      expect(
        WhoStandard.percentileOf(WhoStandard.zOfCentile(3)),
        closeTo(3, 1e-4),
      );
      expect(
        WhoStandard.percentileOf(WhoStandard.zOfCentile(97)),
        closeTo(97, 1e-4),
      );
    });
  });

  group('z-score e percentili', () {
    test('la mediana ha z 0 e percentile 50', () {
      final z = WhoStandard.zScore(
        GrowthIndicator.weight,
        Sex.male,
        0,
        3.3464,
      )!;
      expect(z, closeTo(0, 1e-6));
      expect(WhoStandard.percentileOf(z), closeTo(50, 1e-6));
    });

    test('andata e ritorno: valore della linea P85 → percentile 85', () {
      for (final ind in GrowthIndicator.values) {
        for (final sex in Sex.values) {
          final v = centile(ind, sex, 200, 85);
          final z = WhoStandard.zScore(ind, sex, 200, v)!;
          expect(WhoStandard.percentileOf(z), closeTo(85, 0.01));
        }
      }
    });

    test('percentili noti della normale', () {
      expect(WhoStandard.percentileOf(1.880794), closeTo(97, 0.001));
      expect(WhoStandard.percentileOf(-1.036433), closeTo(15, 0.001));
    });

    test('peso oltre 3 DS: correzione OMS', () {
      final p = WhoStandard.lms(GrowthIndicator.weight, Sex.female, 100)!;
      final sd3 = p.valueAt(3), sd2 = p.valueAt(2);
      // Esattamente un "passo" (sd3 - sd2) oltre +3 DS → z = 4.
      final z = WhoStandard.zScore(
        GrowthIndicator.weight,
        Sex.female,
        100,
        sd3 + (sd3 - sd2),
      )!;
      expect(z, closeTo(4, 1e-9));
    });

    test('fuori da 0-24 mesi nessun confronto', () {
      expect(WhoStandard.lms(GrowthIndicator.weight, Sex.male, 731), isNull);
      expect(
        WhoStandard.zScore(GrowthIndicator.head, Sex.male, -1, 35),
        isNull,
      );
    });
  });
}

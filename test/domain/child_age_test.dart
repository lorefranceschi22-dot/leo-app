import 'package:flutter_test/flutter_test.dart';
import 'package:leo/domain/child_age.dart';

void main() {
  DateTime d(int y, int m, int g) => DateTime(y, m, g);

  group('età di calendario', () {
    test('giorno della nascita', () {
      expect(ageBetween(d(2026, 8, 18), d(2026, 8, 18)), const AgeParts(0, 0));
    });

    test('mesi e giorni', () {
      expect(
        ageBetween(d(2026, 8, 18), d(2026, 11, 30)),
        const AgeParts(3, 12),
      );
    });

    test('il mese non è ancora compiuto', () {
      expect(ageBetween(d(2026, 8, 18), d(2026, 9, 17)), const AgeParts(0, 30));
      expect(ageBetween(d(2026, 8, 18), d(2026, 9, 18)), const AgeParts(1, 0));
    });

    test('nato il 31: a fine febbraio ha un mese', () {
      expect(ageBetween(d(2027, 1, 31), d(2027, 2, 28)), const AgeParts(1, 0));
      expect(ageBetween(d(2027, 1, 31), d(2027, 3, 1)), const AgeParts(1, 1));
    });

    test('il cambio dell’ora legale non toglie un giorno', () {
      expect(ageBetween(d(2026, 3, 28), d(2026, 3, 30)), const AgeParts(0, 2));
    });

    test('oltre l’anno si contano ancora i mesi', () {
      expect(ageBetween(d(2025, 1, 10), d(2026, 3, 15)), const AgeParts(14, 5));
    });

    test('data precedente alla nascita', () {
      expect(ageBetween(d(2026, 8, 18), d(2026, 8, 17)), isNull);
    });
  });

  group('età corretta', () {
    test('a termine: nessuna età corretta', () {
      expect(isPreterm(39, 0), isFalse);
      expect(isPreterm(37, 0), isFalse);
      expect(correctedAge(d(2026, 8, 18), 39, 0, d(2026, 11, 30)), isNull);
    });

    test('gestazione non indicata: nessuna età corretta', () {
      expect(isPreterm(null, null), isFalse);
      expect(correctedAge(d(2026, 8, 18), null, null, d(2026, 11, 30)), isNull);
    });

    test('nato a 32 settimane: 8 settimane in meno', () {
      expect(isPreterm(36, 6), isTrue);
      final birth = d(2026, 8, 1);
      expect(termDate(birth, 32, 0), DateTime.utc(2026, 9, 26));
      expect(
        correctedAge(birth, 32, 0, d(2026, 11, 30)),
        ageBetween(d(2026, 9, 26), d(2026, 11, 30)),
      );
    });

    test('prima del termine l’età corretta non esiste ancora', () {
      expect(correctedAge(d(2026, 8, 1), 32, 0, d(2026, 9, 1)), isNull);
    });
  });

  test('formato AAAA-MM-GG avanti e indietro', () {
    expect(formatYmd(parseYmd('2026-08-18')), '2026-08-18');
  });
}

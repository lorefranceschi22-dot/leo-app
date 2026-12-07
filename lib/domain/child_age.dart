import 'dart:math' as math;

/// Età espressa come mesi compiuti + giorni, come si usa in pediatria
/// fino ai 24 mesi.
class AgeParts {
  const AgeParts(this.months, this.days);
  final int months;
  final int days;

  @override
  bool operator ==(Object other) =>
      other is AgeParts && other.months == months && other.days == days;

  @override
  int get hashCode => Object.hash(months, days);

  @override
  String toString() => '$months mesi, $days giorni';
}

/// Settimane sotto le quali il bambino è pretermine.
const pretermWeeks = 37;

/// Durata di una gravidanza a termine: 40 settimane.
const termDays = 40 * 7;

/// Converte 'AAAA-MM-GG' in una data senza ora (UTC, per evitare l'ora legale).
DateTime parseYmd(String ymd) {
  final p = ymd.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

String formatYmd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Età di calendario: mesi compiuti e giorni rimanenti.
/// Restituisce null se [on] è prima di [from].
AgeParts? ageBetween(DateTime from, DateTime on) {
  final a = dateOnly(from);
  final b = dateOnly(on);
  if (b.isBefore(a)) return null;
  var months = (b.year - a.year) * 12 + b.month - a.month;
  if (_addMonths(a, months).isAfter(b)) months--;
  final days = b.difference(_addMonths(a, months)).inDays;
  return AgeParts(months, days);
}

/// Aggiunge mesi restando nell'ultimo giorno valido (31 gen + 1 = 28/29 feb).
DateTime addMonths(DateTime d, int months) => _addMonths(dateOnly(d), months);

DateTime _addMonths(DateTime d, int months) {
  final total = d.month - 1 + months;
  final year = d.year + total ~/ 12;
  final month = total % 12 + 1;
  final lastDay = DateTime.utc(year, month + 1, 0).day;
  return DateTime.utc(year, month, math.min(d.day, lastDay));
}

/// Età gestazionale alla nascita in giorni, o null se non indicata.
int? gestationTotalDays(int? weeks, int? days) =>
    weeks == null ? null : weeks * 7 + (days ?? 0);

bool isPreterm(int? weeks, int? days) {
  final total = gestationTotalDays(weeks, days);
  return total != null && total < pretermWeeks * 7;
}

/// Data in cui il bambino avrebbe compiuto 40 settimane.
DateTime? termDate(DateTime birth, int? weeks, int? days) {
  final total = gestationTotalDays(weeks, days);
  if (total == null) return null;
  return dateOnly(birth).add(Duration(days: termDays - total));
}

/// Età corretta per i nati pretermine: età calcolata dalla data del termine.
/// Null se non è pretermine o se il termine non è ancora arrivato.
AgeParts? correctedAge(DateTime birth, int? weeks, int? days, DateTime on) {
  if (!isPreterm(weeks, days)) return null;
  return ageBetween(termDate(birth, weeks, days)!, on);
}

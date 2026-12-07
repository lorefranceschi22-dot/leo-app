import '../../data/database.dart';
import '../child_age.dart';
import 'calendars.dart';

/// Calendario vaccinale 0-24 mesi: regole per dose e calcolo delle date.
///
/// Le date sono la **prima data possibile** secondo il calendario ufficiale
/// (es. "2 mesi" = dal giorno in cui il bambino compie 2 mesi). Per i
/// vaccini conta l'età anagrafica, anche per i nati pretermine: la
/// prematurità può solo aggiungere dosi, se il calendario lo prevede.

/// Come si calcola la data di una dose.
enum DoseTiming {
  /// A un'età: [DoseRule.months] mesi compiuti più [DoseRule.days] giorni.
  age,

  /// Anticorpo anti-RSV: alla nascita se si nasce in stagione (ottobre-marzo),
  /// altrimenti all'avvio della campagna di ottobre.
  rsvSeason,

  /// Influenza: dalla prima campagna (ottobre-febbraio) dopo i 6 mesi.
  fluSeason,
}

class VaccineInfo {
  const VaccineInfo({
    required this.id,
    required this.name,
    required this.protects,
    this.note,
  });

  final String id;
  final String name;

  /// Cosa previene, in parole semplici.
  final String protects;
  final String? note;
}

class DoseRule {
  const DoseRule({
    required this.vaccine,
    required this.dose,
    this.months = 0,
    this.days = 0,
    this.timing = DoseTiming.age,
    this.optional = false,
    this.note,
    this.onlyIf,
  });

  /// Id del vaccino (vedi [VaccineInfo.id]).
  final String vaccine;

  /// Numero della dose (1, 2, 3...). La chiave salvata è 'vaccino-dose'.
  final int dose;
  final int months;
  final int days;
  final DoseTiming timing;

  /// Dose che dipende dal prodotto usato (es. 3ª dose di rotavirus):
  /// non viene mai segnalata come mancante.
  final bool optional;
  final String? note;

  /// Condizione sull'età gestazionale in giorni (null = non indicata).
  final bool Function(int? gestationDays)? onlyIf;

  String get key => '$vaccine-$dose';
}

class VaccineCalendarData {
  const VaccineCalendarData({
    required this.id,
    required this.title,
    required this.updated,
    required this.sources,
    required this.vaccines,
    required this.rules,
    this.notes = const [],
  });

  final String id;

  /// Es. "Calendario Regione Lombardia".
  final String title;

  /// Es. "agosto 2026".
  final String updated;
  final List<({String title, String url})> sources;
  final List<VaccineInfo> vaccines;
  final List<DoseRule> rules;

  /// Avvertenze generali mostrate sopra il calendario.
  final List<String> notes;

  VaccineInfo vaccine(String id) => vaccines.firstWhere((v) => v.id == id);
}

enum DoseStatus {
  /// Segnata come fatta dal genitore.
  done,

  /// Data non ancora raggiunta.
  upcoming,

  /// Data raggiunta da poco.
  due,

  /// Data passata da tempo e non segnata: da verificare col centro vaccinale.
  check,
}

class PlannedDose {
  const PlannedDose({
    required this.rule,
    required this.info,
    required this.earliest,
    required this.status,
    this.record,
    this.totalDoses = 1,
  });

  /// Dosi di questo vaccino nel calendario del bambino (per non scrivere
  /// "1ª dose" quando ce n'è una sola).
  final int totalDoses;
  final DoseRule rule;
  final VaccineInfo info;
  final DateTime earliest;
  final DoseStatus status;
  final VaccineDose? record;
}

/// Gruppo di dosi con la stessa data (un "appuntamento").
class DoseGroup {
  const DoseGroup(this.timing, this.months, this.earliest, this.doses);
  final DoseTiming timing;
  final int months;
  final DateTime earliest;
  final List<PlannedDose> doses;

  bool get allDone =>
      doses.every((d) => d.status == DoseStatus.done || d.rule.optional);
}

/// Il calendario da usare e se corrisponde davvero alla regione scelta.
class CalendarChoice {
  const CalendarChoice(this.data, {required this.regionVerified});
  final VaccineCalendarData data;

  /// Falso se la regione è indicata ma il suo calendario non è ancora
  /// stato verificato: si mostra il nazionale con un avviso.
  final bool regionVerified;
}

CalendarChoice calendarFor(String? region) {
  final regional = regionalCalendars[region];
  if (regional != null) return CalendarChoice(regional, regionVerified: true);
  return CalendarChoice(nationalCalendar, regionVerified: region == null);
}

/// Giorni dopo la data prevista oltre i quali una dose non segnata va
/// verificata.
const checkAfterDays = 60;

class VaccinePlanner {
  const VaccinePlanner(this.calendar);
  final VaccineCalendarData calendar;

  /// Dosi previste per il bambino, ordinate per data.
  List<PlannedDose> plan(
    Child child,
    List<VaccineDose> records,
    DateTime today,
  ) {
    final birth = parseYmd(child.birthDate);
    final ga = gestationTotalDays(child.gestationWeeks, child.gestationDays);
    final day = dateOnly(today);
    final byKey = {for (final r in records) r.doseKey: r};
    final out = <PlannedDose>[];
    for (final rule in calendar.rules) {
      if (rule.onlyIf != null && !rule.onlyIf!(ga)) continue;
      final earliest = earliestDate(rule, birth);
      final rec = byKey[rule.key];
      final DoseStatus status;
      if (rec != null) {
        status = DoseStatus.done;
      } else if (earliest.isAfter(day)) {
        status = DoseStatus.upcoming;
      } else if (!rule.optional &&
          day.difference(earliest).inDays > checkAfterDays) {
        status = DoseStatus.check;
      } else {
        status = DoseStatus.due;
      }
      out.add(
        PlannedDose(
          rule: rule,
          info: calendar.vaccine(rule.vaccine),
          earliest: earliest,
          status: status,
          record: rec,
        ),
      );
    }
    final counts = <String, int>{};
    for (final d in out) {
      counts[d.rule.vaccine] = (counts[d.rule.vaccine] ?? 0) + 1;
    }
    final withTotals = [
      for (final d in out)
        PlannedDose(
          rule: d.rule,
          info: d.info,
          earliest: d.earliest,
          status: d.status,
          record: d.record,
          totalDoses: counts[d.rule.vaccine]!,
        ),
    ]..sort((a, b) => a.earliest.compareTo(b.earliest));
    return withTotals;
  }

  /// Raggruppa le dosi per appuntamento (stessa regola di tempo e data).
  static List<DoseGroup> groups(List<PlannedDose> plan) {
    final map = <String, List<PlannedDose>>{};
    for (final d in plan) {
      final k = '${d.rule.timing.name}|${d.earliest}';
      map.putIfAbsent(k, () => []).add(d);
    }
    return [
      for (final ds in map.values)
        DoseGroup(
          ds.first.rule.timing,
          ds.first.rule.months,
          ds.first.earliest,
          ds,
        ),
    ]..sort((a, b) => a.earliest.compareTo(b.earliest));
  }

  /// Prima data possibile per la dose.
  static DateTime earliestDate(DoseRule rule, DateTime birth) {
    final b = dateOnly(birth);
    switch (rule.timing) {
      case DoseTiming.age:
        return addMonths(b, rule.months).add(Duration(days: rule.days));
      case DoseTiming.rsvSeason:
        // Stagione RSV indicativa: ottobre-marzo.
        if (b.month >= 10 || b.month <= 3) return b;
        return DateTime.utc(b.year, 10, 1);
      case DoseTiming.fluSeason:
        final six = addMonths(b, 6);
        if (six.month >= 10 || six.month <= 2) return six;
        return DateTime.utc(six.year, 10, 1);
    }
  }
}

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/child_age.dart';
import '../../domain/vaccines/vaccine_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';

/// Testi e colori dei vaccini, condivisi da scheda Vaccini e Home.
class VaccineText {
  VaccineText(this.l);
  final AppLocalizations l;

  static final _date = DateFormat('d MMMM y', 'it');
  static final _short = DateFormat('d MMM', 'it');

  String date(DateTime d) => _date.format(d);
  String shortDate(DateTime d) => _short.format(d);

  String groupTitle(DoseGroup g) => switch (g.timing) {
    DoseTiming.rsvSeason => l.vacciniGroupRsv,
    DoseTiming.fluSeason => l.vacciniGroupFlu,
    DoseTiming.age =>
      g.months > 0
          ? l.vacciniGroupMonths(g.months)
          : l.vacciniGroupWeeks(g.doses.first.rule.days ~/ 7),
  };

  String doseTitle(PlannedDose d) => d.totalDoses == 1
      ? d.info.name
      : '${d.info.name} · ${l.doseOrdinal(d.rule.dose)}';

  String status(PlannedDose d) => switch (d.status) {
    DoseStatus.done => l.doseDoneOn(date(parseYmd(d.record!.givenOn))),
    DoseStatus.upcoming => l.doseUpcoming(date(d.earliest)),
    DoseStatus.due => l.doseDue(date(d.earliest)),
    DoseStatus.check => l.doseCheck,
  };

  static IconData icon(DoseStatus s) => switch (s) {
    DoseStatus.done => Icons.check_circle_rounded,
    DoseStatus.upcoming => Icons.schedule_rounded,
    DoseStatus.due => Icons.event_available_rounded,
    DoseStatus.check => Icons.help_outline_rounded,
  };

  /// Colori di superficie (le icone restano navy per il contrasto).
  static Color color(DoseStatus s) => switch (s) {
    DoseStatus.done => LeoColors.teal,
    DoseStatus.upcoming => LeoColors.lavender,
    DoseStatus.due => LeoColors.gold,
    DoseStatus.check => LeoColors.coral,
  };
}

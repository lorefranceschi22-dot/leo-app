import 'package:intl/intl.dart';

import '../data/database.dart';
import '../domain/child_age.dart';
import '../l10n/app_localizations.dart';

/// Testi sull'età del bambino, pronti da mostrare.
class AgeLabels {
  AgeLabels(this.l);
  final AppLocalizations l;

  String age(AgeParts a) {
    if (a.months == 0 && a.days == 0) return l.ageNewborn;
    if (a.months == 0) return l.ageDays(a.days);
    if (a.days == 0) return l.ageMonths(a.months);
    return l.ageJoin(l.ageMonths(a.months), l.ageDays(a.days));
  }

  /// Età attuale, es. "3 mesi e 12 giorni".
  String current(Child c, DateTime now) {
    final a = ageBetween(parseYmd(c.birthDate), now);
    return a == null ? '' : age(a);
  }

  /// Riga aggiuntiva per i pretermine, altrimenti null.
  String? corrected(Child c, DateTime now) {
    if (!isPreterm(c.gestationWeeks, c.gestationDays)) return null;
    final birth = parseYmd(c.birthDate);
    final ca = correctedAge(birth, c.gestationWeeks, c.gestationDays, now);
    if (ca != null) return l.ageCorrected(age(ca));
    final term = termDate(birth, c.gestationWeeks, c.gestationDays)!;
    return l.ageBeforeTerm(DateFormat('d MMMM y', 'it').format(term));
  }
}

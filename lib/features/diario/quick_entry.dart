import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../domain/event_details.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import 'diary_format.dart';
import 'sheets/feeding_sheet.dart';
import 'sheets/measurement_sheet.dart';
import 'sheets/quick_sheets.dart';
import 'sheets/sheet_common.dart';
import 'sheets/sleep_sheet.dart';

/// Pezzi della registrazione rapida condivisi da Home e Diario.

enum QuickKind { feeding, bottle, sleep, diaper, measure, other }

/// Pannello di inserimento per un pulsante rapido.
Widget quickSheetFor(
  QuickKind kind, {
  required String childId,
  required DateTime day,
  required List<DiaryEvent> ongoing,
  Side? lastSide,
}) {
  bool running(EventType t) => ongoing.any((e) => e.type == t);
  return switch (kind) {
    QuickKind.feeding => FeedingSheet(
      childId: childId,
      day: day,
      lastSide: lastSide,
      running: running(EventType.breastfeeding),
    ),
    QuickKind.bottle => BottleSheet(childId: childId, day: day),
    QuickKind.sleep => SleepSheet(
      childId: childId,
      day: day,
      running: running(EventType.sleep),
    ),
    QuickKind.diaper => DiaperSheet(childId: childId, day: day),
    QuickKind.measure => MeasurementSheet(childId: childId, day: day),
    QuickKind.other => OtherSheet(childId: childId, day: day),
  };
}

/// Apre un pannello e, dopo il salvataggio o l'eliminazione, mostra il
/// messaggio con "Annulla" nel [messenger] della schermata.
Future<void> openSheetWithUndo(
  BuildContext context,
  GlobalKey<ScaffoldMessengerState> messenger,
  Widget sheet,
) async {
  final l = AppLocalizations.of(context);
  final repo = AppScope.of(context);
  final r = await showEntrySheet(context, child: sheet);
  final m = messenger.currentState;
  if (r == null || m == null) return;
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          r.deleted ? l.deletedWhat(r.label) : l.savedWhat(r.label),
        ),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () {
            if (r.measurement) {
              r.deleted
                  ? repo.restoreMeasurement(r.id)
                  : repo.deleteMeasurement(r.id);
            } else {
              r.deleted ? repo.restoreEvent(r.id) : repo.deleteEvent(r.id);
            }
          },
        ),
      ),
    );
}

/// Riepilogo descrittivo del giorno in "pillole".
class SummaryChips extends StatelessWidget {
  const SummaryChips({super.key, required this.summary});
  final DaySummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = DiaryText(l);
    final chips = [
      (
        EntryStyle.of(EventType.breastfeeding),
        '${l.summaryFeeds(summary.feeds)}'
            '${summary.feeds > 0 ? ' · ${text.duration(summary.feedingTime)}' : ''}',
      ),
      if (summary.bottles > 0)
        (
          EntryStyle.of(EventType.bottle),
          l.summaryBottles(summary.bottles, summary.bottleMl),
        ),
      (
        EntryStyle.of(EventType.sleep),
        l.summarySleep(text.duration(summary.sleep)),
      ),
      (EntryStyle.of(EventType.diaper), l.summaryDiapers(summary.diapers)),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (style, label) in chips)
          Chip(
            avatar: Icon(style.icon, size: 18, color: LeoColors.navy),
            label: Text(label),
            backgroundColor: style.color.withValues(alpha: 0.16),
            side: BorderSide.none,
          ),
      ],
    );
  }
}

/// Sei pulsanti grandi in basso (PDF: registrazione rapida, uso a una mano).
/// Va messo come `bottomNavigationBar` della schermata, così i messaggi
/// "Annulla" compaiono sopra e non lo coprono.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key, required this.onTap});
  final ValueChanged<QuickKind> onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (
        QuickKind.feeding,
        EntryStyle.of(EventType.breastfeeding),
        l.eventBreastfeeding,
      ),
      (QuickKind.bottle, EntryStyle.of(EventType.bottle), l.eventBottle),
      (QuickKind.sleep, EntryStyle.of(EventType.sleep), l.eventSleep),
      (QuickKind.diaper, EntryStyle.of(EventType.diaper), l.eventDiaper),
      (QuickKind.measure, EntryStyle.measure, l.eventMeasure),
      (QuickKind.other, EntryStyle.of(EventType.other), l.eventOther),
    ];
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.9,
            children: [
              for (final (kind, style, label) in items)
                Material(
                  color: style.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onTap(kind),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(style.icon, color: LeoColors.navy),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

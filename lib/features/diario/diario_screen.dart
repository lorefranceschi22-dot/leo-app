import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../data/leo_repository.dart';
import '../../domain/event_details.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/empty_state.dart';
import 'diary_format.dart';
import 'ongoing_card.dart';
import 'sheets/feeding_sheet.dart';
import 'sheets/measurement_sheet.dart';
import 'sheets/quick_sheets.dart';
import 'sheets/sheet_common.dart';
import 'sheets/sleep_sheet.dart';

/// Diario (PDF, sezione 7): giorno, riepilogo, eventi in corso, timeline
/// e pulsanti di registrazione rapida in basso, a portata di pollice.
class DiarioScreen extends StatefulWidget {
  const DiarioScreen({super.key});

  @override
  State<DiarioScreen> createState() => _DiarioScreenState();
}

class _DiarioScreenState extends State<DiarioScreen> {
  /// Giorno mostrato, come mezzanotte locale.
  late DateTime _day = _today;

  /// Messaggi propri del Diario: così "Annulla" compare sopra i pulsanti
  /// rapidi invece che coprirli.
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  // Stream memorizzati per bambino e giorno, per non riaprirli a ogni build.
  String? _streamsKey;
  late Stream<List<DiaryEvent>> _events;
  late Stream<List<Measurement>> _measures;
  late Stream<List<DiaryEvent>> _ongoing;
  late Stream<DiaryEvent?> _lastFeeding;

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool get _isToday => _day == _today;

  void _ensureStreams(LeoRepository repo, String childId) {
    final key = '$childId|$_day';
    if (key == _streamsKey) return;
    _streamsKey = key;
    _events = repo.watchEventsOfDay(childId, _day);
    _measures = repo.watchMeasurementsOfDay(childId, _day);
    _ongoing = repo.watchOngoing(childId);
    _lastFeeding = repo.watchLastOfType(childId, EventType.breastfeeding);
  }

  void _setDay(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    if (day.isAfter(_today)) return;
    setState(() => _day = day);
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(_today.year - 3),
      lastDate: _today,
    );
    if (picked != null) _setDay(picked);
  }

  String _dayLabel(AppLocalizations l) {
    if (_isToday) return l.today;
    if (_day == _today.subtract(const Duration(days: 1))) return l.yesterday;
    return DateFormat('EEE d MMMM', 'it').format(_day);
  }

  /// Apre un pannello e, dopo il salvataggio, mostra "Annulla".
  Future<void> _open(Widget sheet) async {
    final l = AppLocalizations.of(context);
    final repo = AppScope.of(context);
    final r = await showEntrySheet(context, child: sheet);
    final messenger = _messenger.currentState;
    if (r == null || messenger == null) return;
    messenger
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final child = AppScope.stateOf(context).selected;
    if (child == null) return const SizedBox.shrink();
    final repo = AppScope.of(context);
    _ensureStreams(repo, child.id);

    return StreamBuilder<List<DiaryEvent>>(
      stream: _ongoing,
      builder: (context, ongoingSnap) {
        final ongoing = ongoingSnap.data ?? const <DiaryEvent>[];
        return StreamBuilder<DiaryEvent?>(
          stream: _lastFeeding,
          builder: (context, lastSnap) {
            final last = lastSnap.data;
            final lastSide = last == null
                ? null
                : FeedingDetails.fromJson(LeoRepository.decodeDetails(last))
                      .lastSide;
            return ScaffoldMessenger(
              key: _messenger,
              child: Scaffold(
                appBar: AppBar(
                  title: Text(l.diarioTitle),
                  actions: [
                    IconButton(
                      tooltip: l.previousDay,
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () =>
                          _setDay(_day.subtract(const Duration(days: 1))),
                    ),
                    TextButton(
                      onPressed: _pickDay,
                      style: TextButton.styleFrom(
                        foregroundColor: LeoColors.navy,
                      ),
                      child: Text(
                        _dayLabel(l),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l.nextDay,
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: _isToday
                          ? null
                          : () => _setDay(_day.add(const Duration(days: 1))),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                body: _timeline(context, child, ongoing),
                // Nella barra in basso: i messaggi "Annulla" compaiono sopra
                // e non coprono i pulsanti rapidi.
                bottomNavigationBar: _QuickActions(
                  onTap: (kind) =>
                      _open(_sheetFor(kind, child.id, ongoing, lastSide)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetFor(
    _Quick kind,
    String childId,
    List<DiaryEvent> ongoing,
    Side? lastSide,
  ) {
    bool running(EventType t) => ongoing.any((e) => e.type == t);
    return switch (kind) {
      _Quick.feeding => FeedingSheet(
        childId: childId,
        day: _day,
        lastSide: lastSide,
        running: running(EventType.breastfeeding),
      ),
      _Quick.bottle => BottleSheet(childId: childId, day: _day),
      _Quick.sleep => SleepSheet(
        childId: childId,
        day: _day,
        running: running(EventType.sleep),
      ),
      _Quick.diaper => DiaperSheet(childId: childId, day: _day),
      _Quick.measure => MeasurementSheet(childId: childId, day: _day),
      _Quick.other => OtherSheet(childId: childId, day: _day),
    };
  }

  Widget _editSheet(DiaryEvent e) => switch (e.type) {
    EventType.breastfeeding => FeedingSheet(
      childId: e.childId,
      day: _day,
      event: e,
    ),
    EventType.sleep => SleepSheet(childId: e.childId, day: _day, event: e),
    EventType.bottle => BottleSheet(childId: e.childId, day: _day, event: e),
    EventType.diaper => DiaperSheet(childId: e.childId, day: _day, event: e),
    EventType.note ||
    EventType.other => OtherSheet(childId: e.childId, day: _day, event: e),
  };

  Widget _timeline(
    BuildContext context,
    Child child,
    List<DiaryEvent> ongoing,
  ) {
    final l = AppLocalizations.of(context);
    final text = DiaryText(l);
    return StreamBuilder<List<DiaryEvent>>(
      stream: _events,
      builder: (context, evSnap) => StreamBuilder<List<Measurement>>(
        stream: _measures,
        builder: (context, mSnap) {
          if (!evSnap.hasData || !mSnap.hasData) {
            return const SizedBox.shrink();
          }
          final now = DateTime.now();
          final events = evSnap.data!;
          final summary = DaySummary.of(
            events,
            _day,
            now,
            LeoRepository.decodeDetails,
          );
          // Gli eventi in corso hanno la loro scheda in alto (solo su "oggi").
          final showOngoing = _isToday ? ongoing : const <DiaryEvent>[];
          final items = <({DateTime at, Widget tile})>[
            for (final e in events)
              if (!showOngoing.any((o) => o.id == e.id))
                (
                  at: e.startAt,
                  tile: _EntryTile(
                    time: text.time(e.startAt),
                    style: EntryStyle.of(e.type),
                    title: text.title(e),
                    detail: text.detail(e, now),
                    onTap: () => _open(_editSheet(e)),
                  ),
                ),
            for (final m in mSnap.data!)
              (
                at: m.measuredAt,
                tile: _EntryTile(
                  time: text.time(m.measuredAt),
                  style: EntryStyle.measure,
                  title: l.eventMeasure,
                  detail: text.measurement(m),
                  onTap: () => _open(
                    MeasurementSheet(
                      childId: child.id,
                      day: _day,
                      measurement: m,
                    ),
                  ),
                ),
              ),
          ]..sort((a, b) => b.at.compareTo(a.at));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              _SummaryRow(summary: summary, text: text),
              const SizedBox(height: 12),
              for (final o in showOngoing) ...[
                OngoingCard(key: ValueKey(o.id), event: o),
                const SizedBox(height: 12),
              ],
              if (items.isEmpty && showOngoing.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: EmptyState(
                    icon: Icons.event_note_rounded,
                    message: l.diarioEmpty,
                    color: LeoColors.coral,
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const Divider(height: 1, indent: 72),
                        items[i].tile,
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary, required this.text});
  final DaySummary summary;
  final DiaryText text;

  @override
  Widget build(BuildContext context) {
    final l = text.l;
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

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.time,
    required this.style,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final String time;
  final EntryStyle style;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      minVerticalPadding: 12,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: style.color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(style.icon, color: LeoColors.navy),
      ),
      title: Text(title, style: theme.textTheme.titleSmall),
      subtitle: detail.isEmpty ? null : Text(detail),
      trailing: Text(time, style: theme.textTheme.titleSmall),
    );
  }
}

enum _Quick { feeding, bottle, sleep, diaper, measure, other }

/// Sei pulsanti grandi in basso (PDF: registrazione rapida, uso a una mano).
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onTap});
  final ValueChanged<_Quick> onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (
        _Quick.feeding,
        EntryStyle.of(EventType.breastfeeding),
        l.eventBreastfeeding,
      ),
      (_Quick.bottle, EntryStyle.of(EventType.bottle), l.eventBottle),
      (_Quick.sleep, EntryStyle.of(EventType.sleep), l.eventSleep),
      (_Quick.diaper, EntryStyle.of(EventType.diaper), l.eventDiaper),
      (_Quick.measure, EntryStyle.measure, l.eventMeasure),
      (_Quick.other, EntryStyle.of(EventType.other), l.eventOther),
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

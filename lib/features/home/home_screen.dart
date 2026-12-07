import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../data/leo_repository.dart';
import '../../domain/event_details.dart';
import '../../domain/vaccines/vaccine_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/age_text.dart';
import '../diario/diary_format.dart';
import '../diario/ongoing_card.dart';
import '../diario/quick_entry.dart';
import '../vaccini/vaccine_text.dart';

/// Home (PDF, sezione 5): pannello di controllo, non un secondo diario.
/// Bambino, riepilogo di oggi, timer in corso, "ultima volta" e
/// registrazione rapida in basso.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  Timer? _minute;

  String? _streamsKey;
  late Stream<List<DiaryEvent>> _today;
  late Stream<List<DiaryEvent>> _ongoing;
  late Stream<DiaryEvent?> _lastFeed;
  late Stream<DiaryEvent?> _lastBreast;
  late Stream<DiaryEvent?> _lastSleep;
  late Stream<Measurement?> _lastMeasure;
  late Stream<List<VaccineDose>> _vaccineDoses;

  static final _dayTime = DateFormat('d MMM · HH:mm', 'it');

  @override
  void initState() {
    super.initState();
    // Aggiorna i "… fa" ogni minuto.
    _minute = Timer.periodic(
      const Duration(minutes: 1),
      (_) => mounted ? setState(() {}) : null,
    );
  }

  @override
  void dispose() {
    _minute?.cancel();
    super.dispose();
  }

  DateTime get _day {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  void _ensureStreams(LeoRepository repo, String childId) {
    final key = '$childId|$_day';
    if (key == _streamsKey) return;
    _streamsKey = key;
    _today = repo.watchEventsOfDay(childId, _day);
    _ongoing = repo.watchOngoing(childId);
    _lastFeed = repo.watchLastOfTypes(childId, [
      EventType.breastfeeding,
      EventType.bottle,
    ]);
    _lastBreast = repo.watchLastOfType(childId, EventType.breastfeeding);
    _lastSleep = repo.watchLastOfType(childId, EventType.sleep);
    _lastMeasure = repo.watchLastMeasurement(childId);
    _vaccineDoses = repo.watchVaccineDoses(childId);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final child = AppScope.stateOf(context).selected;
    if (child == null) return const SizedBox.shrink();
    _ensureStreams(AppScope.of(context), child.id);

    return _watch2<List<DiaryEvent>, DiaryEvent?>(_ongoing, _lastBreast, (
      ongoing,
      lastBreast,
    ) {
      final ongoingList = ongoing ?? const <DiaryEvent>[];
      final lastSide = lastBreast == null
          ? null
          : FeedingDetails.fromJson(LeoRepository.decodeDetails(lastBreast))
                .lastSide;
      return ScaffoldMessenger(
        key: _messenger,
        child: Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              children: [
                Text(l.homeGreeting, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  l.homeSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                _ChildCard(child: child),
                const SizedBox(height: 16),
                StreamBuilder<List<DiaryEvent>>(
                  stream: _today,
                  builder: (context, snap) => snap.hasData
                      ? SummaryChips(
                          summary: DaySummary.of(
                            snap.data!,
                            _day,
                            DateTime.now(),
                            LeoRepository.decodeDetails,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                for (final o in ongoingList) ...[
                  OngoingCard(key: ValueKey(o.id), event: o),
                  const SizedBox(height: 12),
                ],
                _lastTimes(context, ongoingList),
                const SizedBox(height: 12),
                _nextVaccines(context, child),
              ],
            ),
          ),
          bottomNavigationBar: QuickActions(
            onTap: (kind) => openSheetWithUndo(
              context,
              _messenger,
              quickSheetFor(
                kind,
                childId: child.id,
                day: _day,
                ongoing: ongoingList,
                lastSide: lastSide,
              ),
            ),
          ),
        ),
      );
    });
  }

  /// "Ultima poppata / ultimo sonno / ultima misura" con quanto tempo fa.
  Widget _lastTimes(BuildContext context, List<DiaryEvent> ongoing) {
    final l = AppLocalizations.of(context);
    final text = DiaryText(l);
    final now = DateTime.now();

    String when(DateTime t, {bool sleepEnd = false}) {
      final d = now.difference(t);
      if (d.inHours >= 24) return _dayTime.format(t);
      final elapsed = d.inMinutes < 1 ? l.durationJustNow : text.duration(d);
      return sleepEnd
          ? l.homeSleepEnded(text.time(t), elapsed)
          : l.homeAgo(text.time(t), elapsed);
    }

    return _watch3<DiaryEvent?, DiaryEvent?, Measurement?>(
      _lastFeed,
      _lastSleep,
      _lastMeasure,
      (feed, sleep, measure) {
        final sleepRunning = ongoing.any((e) => e.type == EventType.sleep);
        final rows = <Widget>[
          _LastRow(
            style: EntryStyle.of(feed?.type ?? EventType.breastfeeding),
            title: l.homeLastFeed,
            value: feed == null
                ? l.homeNone
                : '${text.title(feed)}: ${text.detail(feed, now)}',
            when: feed == null ? null : when(feed.startAt),
            onTap: () => context.go('/diario'),
          ),
          if (!sleepRunning)
            _LastRow(
              style: EntryStyle.of(EventType.sleep),
              title: l.homeLastSleep,
              value: sleep == null || sleep.endAt == null
                  ? l.homeNone
                  : text.duration(sleep.endAt!.difference(sleep.startAt)),
              when: sleep?.endAt == null
                  ? null
                  : when(sleep!.endAt!, sleepEnd: true),
              onTap: () => context.go('/diario'),
            ),
          _LastRow(
            style: EntryStyle.measure,
            title: l.homeLastMeasure,
            value: measure == null ? l.homeNone : text.measurement(measure),
            when: measure == null ? null : _dayTime.format(measure.measuredAt),
            onTap: () => context.go('/crescita'),
          ),
        ];
        return Card(
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 72),
                rows[i],
              ],
            ],
          ),
        );
      },
    );
  }

  /// Prossimo appuntamento vaccinale e dosi da verificare.
  Widget _nextVaccines(BuildContext context, Child child) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = VaccineText(l);
    return StreamBuilder<List<VaccineDose>>(
      stream: _vaccineDoses,
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final cal = calendarFor(child.region).data;
        final plan = VaccinePlanner(cal)
            .plan(child, snap.data!, DateTime.now());
        final check = plan.where((d) => d.status == DoseStatus.check).toList();
        final next = VaccinePlanner.groups(plan)
            .where((g) => !g.allDone)
            .firstOrNull;
        final lines = <String>[
          if (next != null)
            '${text.groupTitle(next)} · '
                '${l.vacciniFrom(text.date(next.earliest))}\n'
                '${next.doses.where((d) => d.status != DoseStatus.done).map((d) => d.info.name).toSet().join(', ')}'
          else
            l.homeVaccinesAllDone,
          if (check.isNotEmpty)
            l.homeVaccinesCheck(check.map((d) => text.doseTitle(d)).join(', ')),
        ];
        return Card(
          child: ListTile(
            onTap: () => context.go('/vaccini'),
            minVerticalPadding: 12,
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: LeoColors.purple.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.vaccines_rounded, color: LeoColors.navy),
            ),
            title: Text(
              l.homeNextVaccines,
              style: theme.textTheme.labelLarge?.copyWith(
                color: LeoColors.textSecondary,
              ),
            ),
            subtitle: Text(
              lines.join('\n'),
              style: theme.textTheme.bodyLarge?.copyWith(color: LeoColors.navy),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        );
      },
    );
  }

  static Widget _watch2<A, B>(
    Stream<A> a,
    Stream<B> b,
    Widget Function(A?, B?) build,
  ) => StreamBuilder<A>(
    stream: a,
    builder: (_, sa) => StreamBuilder<B>(
      stream: b,
      builder: (_, sb) => build(sa.data, sb.data),
    ),
  );

  static Widget _watch3<A, B, C>(
    Stream<A> a,
    Stream<B> b,
    Stream<C> c,
    Widget Function(A?, B?, C?) build,
  ) => _watch2<A, B>(
    a,
    b,
    (va, vb) =>
        StreamBuilder<C>(stream: c, builder: (_, sc) => build(va, vb, sc.data)),
  );
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child});
  final Child child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labels = AgeLabels(l);
    final now = DateTime.now();
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: const Color(0xFFCCF4F1),
          child: Text(
            child.name.characters.first.toUpperCase(),
            style: theme.textTheme.titleLarge,
          ),
        ),
        title: Text(child.name, style: theme.textTheme.titleLarge),
        subtitle: Text(
          [
            labels.current(child, now),
            ?labels.corrected(child, now),
          ].join('\n'),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: LeoColors.textSecondary,
        ),
        onTap: () => context.go('/profilo'),
      ),
    );
  }
}

class _LastRow extends StatelessWidget {
  const _LastRow({
    required this.style,
    required this.title,
    required this.value,
    required this.onTap,
    this.when,
  });

  final EntryStyle style;
  final String title;
  final String value;
  final String? when;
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
      title: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: LeoColors.textSecondary,
        ),
      ),
      subtitle: Text(
        [value, ?when].join('\n'),
        style: theme.textTheme.bodyLarge?.copyWith(color: LeoColors.navy),
      ),
    );
  }
}

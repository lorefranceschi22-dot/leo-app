import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../data/leo_repository.dart';
import '../../domain/event_details.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import 'diary_format.dart';

/// Scheda di un evento in corso (sonno o allattamento) con il tempo che
/// scorre e i comandi: cambia lato, pausa/riprendi, fine.
class OngoingCard extends StatefulWidget {
  const OngoingCard({super.key, required this.event, this.clock});

  final DiaryEvent event;
  final DateTime Function()? clock;

  @override
  State<OngoingCard> createState() => _OngoingCardState();
}

class _OngoingCardState extends State<OngoingCard> {
  Timer? _tick;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => mounted ? setState(() {}) : null,
    );
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  LeoRepository get _repo => AppScope.of(context);

  FeedingDetails get _feeding =>
      FeedingDetails.fromJson(LeoRepository.decodeDetails(widget.event));

  Future<void> _update(FeedingDetails f) =>
      _repo.updateDetails(widget.event.id, f.toJson());

  Future<void> _stop() async {
    final now = _now;
    if (widget.event.type == EventType.breastfeeding) {
      await _update(_feeding.pause(now));
    }
    await _repo.stopEvent(widget.event.id, endAt: now);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = DiaryText(l);
    final theme = Theme.of(context);
    final e = widget.event;
    final style = EntryStyle.of(e.type);
    final now = _now;
    final isFeeding = e.type == EventType.breastfeeding;
    final f = isFeeding ? _feeding : null;
    final elapsed = isFeeding ? f!.total(now) : now.difference(e.startAt);

    final buttons = <Widget>[
      if (isFeeding) ...[
        if (f!.isRunning)
          OutlinedButton(
            onPressed: () => _update(
              f.start(f.runningSide == Side.left ? Side.right : Side.left, now),
            ),
            child: Text(
              l.switchTo(
                text.sideShort(
                  f.runningSide == Side.left ? Side.right : Side.left,
                ),
              ),
            ),
          ),
        OutlinedButton(
          onPressed: () => _update(f.isRunning ? f.pause(now) : f.resume(now)),
          child: Text(f.isRunning ? l.pause : l.resume),
        ),
      ],
      FilledButton(onPressed: _stop, child: Text(l.stop)),
    ];

    return Card(
      color: style.color.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: style.color),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(style.icon, color: LeoColors.navy),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text.type(e.type),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  isFeeding && !f!.isRunning ? l.paused : l.ongoing,
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              DiaryText.clock(elapsed),
              style: theme.textTheme.displaySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (isFeeding)
              Text(
                '${l.sideLeftShort} '
                '${DiaryText.clock(Duration(seconds: f!.secondsFor(Side.left, now)))}'
                '  ·  ${l.sideRightShort} '
                '${DiaryText.clock(Duration(seconds: f.secondsFor(Side.right, now)))}',
                style: theme.textTheme.bodyLarge,
              ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: buttons),
          ],
        ),
      ),
    );
  }
}

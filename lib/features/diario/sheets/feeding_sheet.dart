import 'package:material_ui/material_ui.dart';

import '../../../data/app_scope.dart';
import '../../../data/database.dart';
import '../../../data/leo_repository.dart';
import '../../../domain/event_details.dart';
import '../../../l10n/app_localizations.dart';
import '../diary_format.dart';
import 'sheet_common.dart';

/// Allattamento: timer (avvia SX/DX) oppure inserimento a mano.
class FeedingSheet extends StatefulWidget {
  const FeedingSheet({
    super.key,
    required this.childId,
    required this.day,
    this.event,
    this.lastSide,
    this.running = false,
  });

  final String childId;
  final DateTime day;

  /// Evento da modificare (solo allattamenti conclusi).
  final DiaryEvent? event;

  /// Lato dell'ultima poppata, per il suggerimento.
  final Side? lastSide;

  /// C'è già un allattamento in corso: il timer non si può riavviare.
  final bool running;

  @override
  State<FeedingSheet> createState() => _FeedingSheetState();
}

class _FeedingSheetState extends State<FeedingSheet>
    with SingleSubmit<FeedingSheet> {
  late bool _manual;
  late DateTime _start;
  late final TextEditingController _left;
  late final TextEditingController _right;
  late final TextEditingController _note;
  String? _error;

  bool get _today {
    final n = DateTime.now();
    return widget.day.year == n.year &&
        widget.day.month == n.month &&
        widget.day.day == n.day;
  }

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    // Il timer ha senso solo per oggi e per una nuova registrazione.
    _manual = e != null || !_today;
    _start = e?.startAt ?? defaultTimeFor(widget.day, DateTime.now());
    final f = e == null
        ? null
        : FeedingDetails.fromJson(LeoRepository.decodeDetails(e));
    String mins(int? s) => s == null || s == 0 ? '' : '${(s / 60).round()}';
    _left = TextEditingController(text: mins(f?.leftSeconds));
    _right = TextEditingController(text: mins(f?.rightSeconds));
    _note = TextEditingController(text: e?.note);
  }

  @override
  void dispose() {
    _left.dispose();
    _right.dispose();
    _note.dispose();
    super.dispose();
  }

  String get _label => AppLocalizations.of(context).eventBreastfeeding;

  Future<void> _startTimer(Side side) async {
    final repo = AppScope.of(context);
    final now = DateTime.now();
    final id = await repo.addEvent(
      childId: widget.childId,
      type: EventType.breastfeeding,
      startAt: now,
      details: const FeedingDetails().start(side, now).toJson(),
    );
    if (mounted) Navigator.pop(context, SheetResult.saved(id, _label));
  }

  Future<void> _saveManual() async {
    final l = AppLocalizations.of(context);
    final left = int.tryParse(_left.text.trim()) ?? 0;
    final right = int.tryParse(_right.text.trim()) ?? 0;
    if (left <= 0 && right <= 0 || left < 0 || right < 0) {
      setState(() => _error = l.feedingNeedsMinutes);
      return;
    }
    if (_start.isAfter(DateTime.now())) {
      setState(() => _error = l.timeInFuture);
      return;
    }
    final details = FeedingDetails.manual(
      leftMinutes: left,
      rightMinutes: right,
      lastSide: widget.event == null
          ? null
          : FeedingDetails.fromJson(LeoRepository.decodeDetails(widget.event!))
                .lastSide,
    );
    final end = _start.add(details.total(_start));
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final repo = AppScope.of(context);
    final e = widget.event;
    String id;
    if (e == null) {
      id = await repo.addEvent(
        childId: widget.childId,
        type: EventType.breastfeeding,
        startAt: _start,
        endAt: end,
        details: details.toJson(),
        note: note,
      );
    } else {
      id = e.id;
      await repo.editEvent(
        e,
        startAt: _start,
        endAt: end,
        details: details.toJson(),
        note: note,
      );
    }
    if (mounted) Navigator.pop(context, SheetResult.saved(id, _label));
  }

  Future<void> _delete() async {
    await AppScope.of(context).deleteEvent(widget.event!.id);
    if (mounted) {
      Navigator.pop(context, SheetResult.deleted(widget.event!.id, _label));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = DiaryText(l);
    final theme = Theme.of(context);
    final style = EntryStyle.of(EventType.breastfeeding);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(
          title: l.eventBreastfeeding,
          icon: style.icon,
          color: style.color,
        ),
        if (widget.lastSide != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l.lastSide(text.side(widget.lastSide!)),
              style: theme.textTheme.titleMedium,
            ),
          ),
        if (widget.event == null && _today)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l.useTimer)),
                ButtonSegment(value: true, label: Text(l.manualEntry)),
              ],
              selected: {_manual},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _manual = s.first;
                _error = null;
              }),
            ),
          ),
        if (!_manual) ...[
          if (widget.running)
            Text(l.alreadyRunning, style: theme.textTheme.bodyLarge)
          else
            Row(
              children: [
                for (final side in Side.values) ...[
                  if (side == Side.right) const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 72,
                      // Nessun lato "consigliato": LEO mostra solo l'ultimo.
                      child: FilledButton(
                        onPressed: () => submitOnce(() => _startTimer(side)),
                        child: Text(
                          side == Side.left ? l.startLeft : l.startRight,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ] else ...[
          DateTimeField(
            label: l.startTime,
            value: _start,
            onChanged: (v) => setState(() => _start = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _left,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.minutesLeft),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _right,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.minutesRight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: l.noteOptional),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          SheetActions(
            onSave: () => submitOnce(_saveManual),
            onDelete: widget.event == null ? null : () => submitOnce(_delete),
          ),
        ],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../data/app_scope.dart';
import '../../../data/database.dart';
import '../../../l10n/app_localizations.dart';
import '../diary_format.dart';
import 'sheet_common.dart';

/// Sonno: "Inizia ora" (timer) oppure inizio e fine a mano.
class SleepSheet extends StatefulWidget {
  const SleepSheet({
    super.key,
    required this.childId,
    required this.day,
    this.event,
    this.running = false,
  });

  final String childId;
  final DateTime day;
  final DiaryEvent? event;
  final bool running;

  @override
  State<SleepSheet> createState() => _SleepSheetState();
}

class _SleepSheetState extends State<SleepSheet> with SingleSubmit<SleepSheet> {
  late bool _manual;
  late DateTime _start;
  DateTime? _end;
  late final TextEditingController _note;
  String? _error;

  bool get _today {
    final n = DateTime.now();
    return widget.day.year == n.year &&
        widget.day.month == n.month &&
        widget.day.day == n.day;
  }

  /// Un sonno in corso si modifica solo nell'inizio (la fine la dà "Fine").
  bool get _editingOngoing =>
      widget.event != null && widget.event!.endAt == null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _manual = e != null || !_today;
    final now = DateTime.now();
    _end = e?.endAt ?? (e == null ? defaultTimeFor(widget.day, now) : null);
    _start = e?.startAt ?? _end!.subtract(const Duration(hours: 1));
    _note = TextEditingController(text: e?.note);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String get _label => AppLocalizations.of(context).eventSleep;

  Future<void> _startNow() async {
    final id = await AppScope.of(context).addEvent(
      childId: widget.childId,
      type: EventType.sleep,
      startAt: DateTime.now(),
    );
    if (mounted) Navigator.pop(context, SheetResult.saved(id, _label));
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    if (_start.isAfter(now) || (_end?.isAfter(now) ?? false)) {
      setState(() => _error = l.timeInFuture);
      return;
    }
    if (_end != null && !_end!.isAfter(_start)) {
      setState(() => _error = l.endBeforeStart);
      return;
    }
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final repo = AppScope.of(context);
    final e = widget.event;
    String id;
    if (e == null) {
      id = await repo.addEvent(
        childId: widget.childId,
        type: EventType.sleep,
        startAt: _start,
        endAt: _end,
        note: note,
      );
    } else {
      id = e.id;
      await repo.editEvent(e, startAt: _start, endAt: _end, note: note);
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
    final theme = Theme.of(context);
    final style = EntryStyle.of(EventType.sleep);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: l.eventSleep, icon: style.icon, color: style.color),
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
        if (!_manual)
          widget.running
              ? Text(l.alreadyRunning, style: theme.textTheme.bodyLarge)
              : SizedBox(
                  height: 72,
                  child: FilledButton.icon(
                    onPressed: () => submitOnce(_startNow),
                    icon: const Icon(Icons.bedtime_rounded),
                    label: Text(l.startNow),
                  ),
                )
        else ...[
          DateTimeField(
            label: l.startTime,
            value: _start,
            onChanged: (v) => setState(() => _start = v),
          ),
          if (!_editingOngoing) ...[
            const SizedBox(height: 12),
            DateTimeField(
              label: l.endTime,
              value: _end!,
              onChanged: (v) => setState(() => _end = v),
            ),
          ],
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
            onSave: () => submitOnce(_save),
            onDelete: widget.event == null ? null : () => submitOnce(_delete),
          ),
        ],
      ],
    );
  }
}

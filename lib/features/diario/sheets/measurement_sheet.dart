import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../../data/app_scope.dart';
import '../../../data/database.dart';
import '../../../l10n/app_localizations.dart';
import '../diary_format.dart';
import 'sheet_common.dart';

/// Misure (PDF, sezione 8): peso, lunghezza e circonferenza cranica
/// indipendenti; basta una sola per salvare.
class MeasurementSheet extends StatefulWidget {
  const MeasurementSheet({
    super.key,
    required this.childId,
    required this.day,
    this.measurement,
  });

  final String childId;
  final DateTime day;
  final Measurement? measurement;

  @override
  State<MeasurementSheet> createState() => _MeasurementSheetState();
}

class _MeasurementSheetState extends State<MeasurementSheet>
    with SingleSubmit<MeasurementSheet> {
  late DateTime _time;
  late final TextEditingController _weight;
  late final TextEditingController _length;
  late final TextEditingController _head;
  late final TextEditingController _note;
  String? _error;

  // Limiti larghi, solo per intercettare errori di battitura.
  static const _weightKg = (0.3, 30.0);
  static const _lengthCm = (20.0, 130.0);
  static const _headCm = (20.0, 60.0);

  @override
  void initState() {
    super.initState();
    final m = widget.measurement;
    String fmt(int? v, int div) => v == null
        ? ''
        : (v / div)
              .toString()
              .replaceAll('.', ',')
              .replaceAll(RegExp(r',0$'), '');
    _time = m?.measuredAt ?? defaultTimeFor(widget.day, DateTime.now());
    _weight = TextEditingController(text: fmt(m?.weightGrams, 1000));
    _length = TextEditingController(text: fmt(m?.lengthMm, 10));
    _head = TextEditingController(text: fmt(m?.headCircumferenceMm, 10));
    _note = TextEditingController(text: m?.note);
  }

  @override
  void dispose() {
    _weight.dispose();
    _length.dispose();
    _head.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Converte il testo in unità intere; `invalid` se scritto ma fuori range.
  ({int? value, bool invalid}) _read(
    TextEditingController c,
    (double, double) range,
    int factor,
  ) {
    if (c.text.trim().isEmpty) return (value: null, invalid: false);
    final v = parseDecimal(c.text);
    if (v == null || v < range.$1 || v > range.$2) {
      return (value: null, invalid: true);
    }
    return (value: (v * factor).round(), invalid: false);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final w = _read(_weight, _weightKg, 1000);
    final len = _read(_length, _lengthCm, 10);
    final h = _read(_head, _headCm, 10);
    if (w.invalid || len.invalid || h.invalid) {
      return setState(() => _error = l.measureInvalid);
    }
    if (w.value == null && len.value == null && h.value == null) {
      return setState(() => _error = l.measureAtLeastOne);
    }
    if (_time.isAfter(DateTime.now())) {
      return setState(() => _error = l.timeInFuture);
    }
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final repo = AppScope.of(context);
    final m = widget.measurement;
    String id;
    if (m == null) {
      id = await repo.addMeasurement(
        childId: widget.childId,
        measuredAt: _time,
        weightGrams: w.value,
        lengthMm: len.value,
        headCircumferenceMm: h.value,
        note: note,
      );
    } else {
      id = m.id;
      await repo.updateMeasurement(
        m.copyWith(
          measuredAt: _time,
          weightGrams: Value(w.value),
          lengthMm: Value(len.value),
          headCircumferenceMm: Value(h.value),
          note: Value(note),
        ),
      );
    }
    if (mounted) {
      Navigator.pop(
        context,
        SheetResult.saved(id, l.eventMeasure, measurement: true),
      );
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    await AppScope.of(context).deleteMeasurement(widget.measurement!.id);
    if (mounted) {
      Navigator.pop(
        context,
        SheetResult.deleted(
          widget.measurement!.id,
          l.eventMeasure,
          measurement: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(
          title: l.eventMeasure,
          icon: EntryStyle.measure.icon,
          color: EntryStyle.measure.color,
        ),
        Text(
          l.measureHelp,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _weight,
          keyboardType: decimal,
          decoration: InputDecoration(labelText: l.measureWeight),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _length,
          keyboardType: decimal,
          decoration: InputDecoration(labelText: l.measureLength),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _head,
          keyboardType: decimal,
          decoration: InputDecoration(labelText: l.measureHead),
        ),
        const SizedBox(height: 16),
        DateTimeField(
          label: l.time,
          value: _time,
          onChanged: (v) => setState(() => _time = v),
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
          onSave: () => submitOnce(_save),
          onDelete: widget.measurement == null
              ? null
              : () => submitOnce(_delete),
        ),
      ],
    );
  }
}

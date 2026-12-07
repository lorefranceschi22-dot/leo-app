import 'package:material_ui/material_ui.dart';

import '../../../data/app_scope.dart';
import '../../../data/database.dart';
import '../../../data/leo_repository.dart';
import '../../../domain/event_details.dart';
import '../../../l10n/app_localizations.dart';
import '../diary_format.dart';
import 'sheet_common.dart';

/// Base comune per i pannelli "istantanei" (biberon, pannolino, altro):
/// orario, contenuto specifico, nota, Salva/Elimina.
abstract class _InstantSheetState<T extends StatefulWidget> extends State<T>
    with SingleSubmit<T> {
  String get childId;
  DateTime get day;
  DiaryEvent? get event;
  EventType get type;

  late DateTime time;
  late final TextEditingController note;
  String? error;

  @override
  void initState() {
    super.initState();
    time = event?.startAt ?? defaultTimeFor(day, DateTime.now());
    note = TextEditingController(text: event?.note);
  }

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  /// Dettagli da salvare, o null se il contenuto non è valido (in quel caso
  /// imposta [error]).
  Map<String, Object?>? buildDetails(AppLocalizations l);

  String label(AppLocalizations l) => DiaryText(l).type(type);

  Widget content(BuildContext context, AppLocalizations l);

  Future<void> save() async {
    final l = AppLocalizations.of(context);
    setState(() => error = null);
    final details = buildDetails(l);
    if (details == null) return setState(() {});
    if (time.isAfter(DateTime.now())) {
      return setState(() => error = l.timeInFuture);
    }
    final n = note.text.trim().isEmpty ? null : note.text.trim();
    final repo = AppScope.of(context);
    final e = event;
    String id;
    if (e == null) {
      id = await repo.addEvent(
        childId: childId,
        type: type,
        startAt: time,
        details: details,
        note: n,
      );
    } else {
      id = e.id;
      await repo.editEvent(e, startAt: time, details: details, note: n);
    }
    if (mounted) Navigator.pop(context, SheetResult.saved(id, label(l)));
  }

  Future<void> delete() async {
    final l = AppLocalizations.of(context);
    await AppScope.of(context).deleteEvent(event!.id);
    if (mounted) {
      Navigator.pop(context, SheetResult.deleted(event!.id, label(l)));
    }
  }

  String headerTitle(AppLocalizations l) => DiaryText(l).type(type);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = EntryStyle.of(type);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(
          title: headerTitle(l),
          icon: style.icon,
          color: style.color,
        ),
        content(context, l),
        const SizedBox(height: 16),
        DateTimeField(
          label: l.time,
          value: time,
          onChanged: (v) => setState(() => time = v),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: note,
          decoration: InputDecoration(labelText: l.noteOptional),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        SheetActions(
          onSave: () => submitOnce(save),
          onDelete: event == null ? null : () => submitOnce(delete),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- Biberon

class BottleSheet extends StatefulWidget {
  const BottleSheet({
    super.key,
    required this.childId,
    required this.day,
    this.event,
  });
  final String childId;
  final DateTime day;
  final DiaryEvent? event;

  @override
  State<BottleSheet> createState() => _BottleSheetState();
}

class _BottleSheetState extends _InstantSheetState<BottleSheet> {
  static const presets = [60, 90, 120, 150, 180];
  late final TextEditingController _ml;
  MilkType? _milk;

  @override
  String get childId => widget.childId;
  @override
  DateTime get day => widget.day;
  @override
  DiaryEvent? get event => widget.event;
  @override
  EventType get type => EventType.bottle;

  @override
  void initState() {
    super.initState();
    final b = event == null
        ? null
        : BottleDetails.fromJson(LeoRepository.decodeDetails(event!));
    _ml = TextEditingController(text: b == null ? '' : '${b.ml}');
    _milk = b?.milk;
  }

  @override
  void dispose() {
    _ml.dispose();
    super.dispose();
  }

  @override
  Map<String, Object?>? buildDetails(AppLocalizations l) {
    final ml = int.tryParse(_ml.text.trim());
    if (ml == null || ml < 1 || ml > 500) {
      error = l.bottleMlInvalid;
      return null;
    }
    return BottleDetails(ml: ml, milk: _milk).toJson();
  }

  @override
  Widget content(BuildContext context, AppLocalizations l) {
    final text = DiaryText(l);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in presets)
              ChoiceChip(
                label: Text(l.ml(p)),
                selected: _ml.text == '$p',
                onSelected: (_) => setState(() => _ml.text = '$p'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _ml,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l.bottleMl),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        SegmentedButton<MilkType?>(
          segments: [
            for (final m in MilkType.values)
              ButtonSegment(value: m, label: Text(text.milk(m))),
          ],
          selected: {_milk},
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          onSelectionChanged: (s) =>
              setState(() => _milk = s.isEmpty ? null : s.first),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Pannolino

class DiaperSheet extends StatefulWidget {
  const DiaperSheet({
    super.key,
    required this.childId,
    required this.day,
    this.event,
  });
  final String childId;
  final DateTime day;
  final DiaryEvent? event;

  @override
  State<DiaperSheet> createState() => _DiaperSheetState();
}

enum _Diaper { pee, poo, both }

class _DiaperSheetState extends _InstantSheetState<DiaperSheet> {
  _Diaper _value = _Diaper.pee;

  @override
  String get childId => widget.childId;
  @override
  DateTime get day => widget.day;
  @override
  DiaryEvent? get event => widget.event;
  @override
  EventType get type => EventType.diaper;

  @override
  void initState() {
    super.initState();
    if (event != null) {
      final d = DiaperDetails.fromJson(LeoRepository.decodeDetails(event!));
      _value = d.pee && d.poo
          ? _Diaper.both
          : (d.poo ? _Diaper.poo : _Diaper.pee);
    }
  }

  @override
  Map<String, Object?>? buildDetails(AppLocalizations l) => DiaperDetails(
    pee: _value != _Diaper.poo,
    poo: _value != _Diaper.pee,
  ).toJson();

  @override
  Widget content(BuildContext context, AppLocalizations l) =>
      SegmentedButton<_Diaper>(
        segments: [
          ButtonSegment(value: _Diaper.pee, label: Text(l.diaperPee)),
          ButtonSegment(value: _Diaper.poo, label: Text(l.diaperPoo)),
          ButtonSegment(value: _Diaper.both, label: Text(l.diaperBoth)),
        ],
        selected: {_value},
        showSelectedIcon: false,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, 56)),
        ),
        onSelectionChanged: (s) => setState(() => _value = s.first),
      );
}

// ----------------------------------------------------------------- Altro

class OtherSheet extends StatefulWidget {
  const OtherSheet({
    super.key,
    required this.childId,
    required this.day,
    this.event,
  });
  final String childId;
  final DateTime day;
  final DiaryEvent? event;

  @override
  State<OtherSheet> createState() => _OtherSheetState();
}

class _OtherSheetState extends _InstantSheetState<OtherSheet> {
  OtherKind _kind = OtherKind.temperature;
  late final TextEditingController _value;
  late final TextEditingController _text;

  @override
  String get childId => widget.childId;
  @override
  DateTime get day => widget.day;
  @override
  DiaryEvent? get event => widget.event;

  /// Le note libere hanno un tipo proprio; il resto è "Altro".
  @override
  EventType get type =>
      _kind == OtherKind.other ? EventType.note : EventType.other;

  @override
  String label(AppLocalizations l) => DiaryText(l).otherKind(_kind);

  @override
  String headerTitle(AppLocalizations l) => l.eventOther;

  @override
  void initState() {
    super.initState();
    final e = event;
    if (e != null && e.type == EventType.other) {
      final o = OtherDetails.fromJson(LeoRepository.decodeDetails(e));
      _kind = o.kind;
      _value = TextEditingController(
        text: o.celsius?.toString().replaceAll('.', ',') ?? '',
      );
      _text = TextEditingController(text: o.text);
    } else {
      if (e?.type == EventType.note) _kind = OtherKind.other;
      _value = TextEditingController();
      _text = TextEditingController();
    }
  }

  @override
  void dispose() {
    _value.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Map<String, Object?>? buildDetails(AppLocalizations l) {
    switch (_kind) {
      case OtherKind.temperature:
        final c = parseDecimal(_value.text);
        if (c == null || c < minCelsius || c > maxCelsius) {
          error = l.temperatureInvalid;
          return null;
        }
        return OtherDetails(kind: _kind, celsius: c).toJson();
      case OtherKind.medicine:
        if (_text.text.trim().isEmpty) {
          error = l.textRequired;
          return null;
        }
        return OtherDetails(kind: _kind, text: _text.text.trim()).toJson();
      case OtherKind.bath:
        return OtherDetails(kind: _kind).toJson();
      case OtherKind.other:
        // Nota libera: il testo sta nel campo nota.
        if (note.text.trim().isEmpty) {
          error = l.textRequired;
          return null;
        }
        return const {};
    }
  }

  @override
  Future<void> save() async {
    // Cambiare da nota ad "altro" (o viceversa) cambia il tipo dell'evento:
    // si crea la nuova voce e si elimina la vecchia.
    final old = event;
    if (old != null && old.type != type) {
      final l = AppLocalizations.of(context);
      final details = buildDetails(l);
      if (details == null) return setState(() {});
      final repo = AppScope.of(context);
      final n = note.text.trim().isEmpty ? null : note.text.trim();
      final id = await repo.addEvent(
        childId: childId,
        type: type,
        startAt: time,
        details: details,
        note: n,
      );
      await repo.deleteEvent(old.id);
      if (mounted) Navigator.pop(context, SheetResult.saved(id, label(l)));
      return;
    }
    return super.save();
  }

  @override
  Widget content(BuildContext context, AppLocalizations l) {
    final text = DiaryText(l);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in OtherKind.values)
              ChoiceChip(
                label: Text(text.otherKind(k)),
                selected: _kind == k,
                onSelected: (_) => setState(() {
                  _kind = k;
                  error = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_kind == OtherKind.temperature)
          TextField(
            controller: _value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l.temperatureValue),
          ),
        if (_kind == OtherKind.medicine) ...[
          TextField(
            controller: _text,
            decoration: InputDecoration(labelText: l.medicineText),
          ),
          const SizedBox(height: 6),
          Text(
            l.medicineHelp,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

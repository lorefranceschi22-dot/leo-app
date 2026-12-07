import 'package:drift/drift.dart' show Value;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../domain/child_age.dart';
import '../../l10n/app_localizations.dart';
import '../../domain/vaccines/regions.dart';
import '../../theme/leo_colors.dart';

/// Modulo del profilo bambino, usato sia al primo avvio sia da Profilo.
/// Obbligatori solo nome e data di nascita.
class ChildForm extends StatefulWidget {
  const ChildForm({super.key, this.child, required this.onSaved, this.clock});

  /// Profilo da modificare; null per crearne uno nuovo.
  final Child? child;

  /// Chiamata dopo il salvataggio con l'id del bambino.
  final void Function(String id) onSaved;
  final DateTime Function()? clock;

  @override
  State<ChildForm> createState() => _ChildFormState();
}

class _ChildFormState extends State<ChildForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _note;
  DateTime? _birth;
  Sex? _sex;
  String? _region;
  int? _weeks;
  int? _days;
  bool _saving = false;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    final c = widget.child;
    _name = TextEditingController(text: c?.name);
    _note = TextEditingController(text: c?.note);
    _birth = c == null ? null : parseYmd(c.birthDate);
    _sex = c?.sex;
    _region = c?.region;
    _weeks = c?.gestationWeeks;
    _days = c?.gestationDays;
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickBirth() async {
    final today = dateOnly(_now);
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? today,
      firstDate: DateTime(today.year - 6),
      lastDate: today,
      helpText: AppLocalizations.of(context).childBirthDate,
    );
    if (picked != null) setState(() => _birth = dateOnly(picked));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final repo = AppScope.of(context);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final days = _weeks == null ? null : (_days ?? 0);
    String id;
    final existing = widget.child;
    if (existing == null) {
      id = await repo.addChild(
        name: _name.text,
        birthDate: formatYmd(_birth!),
        sex: _sex,
        region: _region,
        gestationWeeks: _weeks,
        gestationDays: days,
        note: note,
      );
    } else {
      id = existing.id;
      await repo.updateChild(
        existing.copyWith(
          name: _name.text,
          birthDate: formatYmd(_birth!),
          sex: Value(_sex),
          region: Value(_region),
          gestationWeeks: Value(_weeks),
          gestationDays: Value(days),
          note: Value(note),
        ),
      );
    }
    if (!mounted) return;
    setState(() => _saving = false);
    widget.onSaved(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final helpStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final dateText = _birth == null
        ? ''
        : DateFormat('d MMMM y', 'it').format(_birth!);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            decoration: InputDecoration(labelText: l.childName),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? l.childNameRequired : null,
          ),
          const SizedBox(height: 8),
          FormField<DateTime>(
            initialValue: _birth,
            validator: (_) {
              if (_birth == null) return l.childBirthDateRequired;
              if (_birth!.isAfter(dateOnly(_now))) {
                return l.childBirthDateFuture;
              }
              return null;
            },
            builder: (field) => InkWell(
              onTap: () async {
                await _pickBirth();
                field.didChange(_birth);
              },
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l.childBirthDate,
                  errorText: field.errorText,
                  suffixIcon: const Icon(Icons.calendar_today_rounded),
                ),
                isEmpty: _birth == null,
                child: Text(dateText),
              ),
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            initialValue: _region,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.childRegion),
            items: [
              DropdownMenuItem(value: null, child: Text(l.childRegionUnset)),
              for (final r in regions)
                DropdownMenuItem(value: r.code, child: Text(r.name)),
            ],
            onChanged: (v) => setState(() => _region = v),
          ),
          const SizedBox(height: 6),
          Text(l.childRegionHelp, style: helpStyle),
          const SizedBox(height: 24),
          Text(l.childSex, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<Sex?>(
            segments: [
              ButtonSegment(value: Sex.female, label: Text(l.childSexFemale)),
              ButtonSegment(value: Sex.male, label: Text(l.childSexMale)),
              ButtonSegment(value: null, label: Text(l.childSexUnset)),
            ],
            selected: {_sex},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _sex = s.first),
          ),
          const SizedBox(height: 6),
          Text(l.childSexHelp, style: helpStyle),
          const SizedBox(height: 24),
          Text(l.childGestation, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: _weeks,
                  decoration: InputDecoration(labelText: l.childGestationWeeks),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(l.childGestationUnknown),
                    ),
                    for (var w = 22; w <= 44; w++)
                      DropdownMenuItem(value: w, child: Text('$w')),
                  ],
                  onChanged: (w) => setState(() {
                    _weeks = w;
                    if (w == null) _days = null;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey(_weeks == null),
                  initialValue: _weeks == null ? null : (_days ?? 0),
                  decoration: InputDecoration(labelText: l.childGestationDays),
                  items: [
                    for (var d = 0; d <= 6; d++)
                      DropdownMenuItem(value: d, child: Text('+$d')),
                  ],
                  onChanged: _weeks == null
                      ? null
                      : (d) => setState(() => _days = d),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.childGestationHelp, style: helpStyle),
          const SizedBox(height: 24),
          TextFormField(
            controller: _note,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(labelText: l.childNote),
          ),
          const SizedBox(height: 32),
          FilledButton(onPressed: _saving ? null : _save, child: Text(l.save)),
        ],
      ),
    );
  }
}

/// Schermata a sé per creare o modificare un profilo (da Profilo).
class ChildFormScreen extends StatelessWidget {
  const ChildFormScreen({super.key, this.childId});

  final String? childId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.stateOf(context);
    final child = childId == null
        ? null
        : state.children.where((c) => c.id == childId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(child == null ? l.childNew : l.childEdit),
        actions: [
          if (child != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              color: LeoColors.coralText,
              onPressed: () => _confirmDelete(context, child),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: ChildForm(
            child: child,
            onSaved: (id) {
              if (child == null) state.select(id);
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Child child) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.childDeleteTitle(child.name)),
        content: Text(l.childDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: LeoColors.coralText),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final repo = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await repo.deleteChild(child.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.childDeleted(child.name)),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () => repo.restoreChild(child.id),
        ),
      ),
    );
    if (context.mounted) Navigator.of(context).pop();
  }
}

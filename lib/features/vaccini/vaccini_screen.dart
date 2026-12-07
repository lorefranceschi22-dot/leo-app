import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../domain/child_age.dart';
import '../../domain/vaccines/regions.dart';
import '../../domain/vaccines/vaccine_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../diario/sheets/sheet_common.dart';
import 'vaccine_text.dart';

/// Calendario vaccinale del bambino selezionato, consultabile subito:
/// date calcolate dalla nascita, dosi da segnare come fatte.
class VacciniScreen extends StatefulWidget {
  const VacciniScreen({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  State<VacciniScreen> createState() => _VacciniScreenState();
}

class _VacciniScreenState extends State<VacciniScreen> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  String? _childId;
  late Stream<List<VaccineDose>> _doses;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  Future<void> _openDose(Child child, PlannedDose dose) async {
    final l = AppLocalizations.of(context);
    final repo = AppScope.of(context);
    final text = VaccineText(l);
    final result = await showEntrySheet(
      context,
      child: _DoseSheet(child: child, dose: dose, now: _now),
    );
    final m = _messenger.currentState;
    if (result == null || m == null) return;
    m
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.deleted
                ? l.doseUnmarked
                : l.doseMarked(text.doseTitle(dose)),
          ),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () => result.deleted
                ? repo.restoreVaccineDose(result.id)
                : (dose.record == null
                      ? repo.deleteVaccineDose(result.id)
                      : repo.markVaccineDose(
                          childId: child.id,
                          doseKey: dose.rule.key,
                          givenOn: dose.record!.givenOn,
                          note: dose.record!.note,
                        )),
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
    if (child.id != _childId) {
      _childId = child.id;
      _doses = AppScope.of(context).watchVaccineDoses(child.id);
    }
    final choice = calendarFor(child.region);
    final cal = choice.data;
    final text = VaccineText(l);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: LeoColors.textSecondary,
    );
    final preterm = isPreterm(child.gestationWeeks, child.gestationDays);

    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        appBar: AppBar(title: Text(l.vacciniTitle)),
        body: StreamBuilder<List<VaccineDose>>(
          stream: _doses,
          builder: (context, snap) {
            if (!snap.hasData) return const SizedBox.shrink();
            final plan = VaccinePlanner(cal).plan(child, snap.data!, _now);
            final groups = VaccinePlanner.groups(plan);
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                // Quale calendario e quanto è aggiornato.
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.vacciniUpdated(cal.title, cal.updated),
                          style: theme.textTheme.titleSmall,
                        ),
                        if (!choice.regionVerified) ...[
                          const SizedBox(height: 8),
                          Text(
                            l.vacciniNotVerified(
                              regionByCode(child.region)?.name ?? '',
                            ),
                          ),
                        ],
                        if (child.region == null) ...[
                          const SizedBox(height: 8),
                          Text(l.vacciniNoRegion),
                          TextButton(
                            onPressed: () =>
                                context.push('/profilo/bambino/${child.id}'),
                            child: Text(l.vacciniSetRegion),
                          ),
                        ],
                        if (preterm) ...[
                          const SizedBox(height: 8),
                          Text(l.vacciniPreterm(child.gestationWeeks!)),
                        ],
                        for (final n in cal.notes) ...[
                          const SizedBox(height: 8),
                          Text(n, style: theme.textTheme.bodyMedium),
                        ],
                        const SizedBox(height: 8),
                        Text(l.vacciniDisclaimer, style: small),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (final g in groups) ...[
                  _GroupCard(
                    group: g,
                    text: text,
                    onTap: (d) => _openDose(child, d),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                Text(l.vacciniSources, style: theme.textTheme.titleSmall),
                for (final s in cal.sources)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: SelectableText('${s.title}\n${s.url}', style: small),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.text,
    required this.onTap,
  });

  final DoseGroup group;
  final VaccineText text;
  final ValueChanged<PlannedDose> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = text.l;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text.groupTitle(group),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        l.vacciniFrom(text.date(group.earliest)),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: LeoColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (group.allDone)
                  Chip(
                    avatar: const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: LeoColors.navy,
                    ),
                    label: Text(l.vacciniAllDone),
                    backgroundColor: LeoColors.teal.withValues(alpha: 0.2),
                    side: BorderSide.none,
                  ),
              ],
            ),
          ),
          for (final d in group.doses)
            ListTile(
              onTap: () => onTap(d),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: VaccineText.color(d.status).withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(VaccineText.icon(d.status), color: LeoColors.navy),
              ),
              title: Text(text.doseTitle(d)),
              subtitle: Text(
                [
                  text.status(d),
                  if (d.rule.optional && d.status != DoseStatus.done)
                    l.doseOptional,
                ].join('\n'),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// Dettaglio di una dose: cosa previene, note, segna come fatta.
class _DoseSheet extends StatefulWidget {
  const _DoseSheet({
    required this.child,
    required this.dose,
    required this.now,
  });

  final Child child;
  final PlannedDose dose;
  final DateTime now;

  @override
  State<_DoseSheet> createState() => _DoseSheetState();
}

class _DoseSheetState extends State<_DoseSheet> {
  late DateTime _date;
  late final TextEditingController _note;

  @override
  void initState() {
    super.initState();
    final r = widget.dose.record;
    final today = dateOnly(widget.now);
    _date = r != null ? parseYmd(r.givenOn) : today;
    _note = TextEditingController(text: r?.note);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final birth = parseYmd(widget.child.birthDate);
    final today = dateOnly(widget.now);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: birth,
      lastDate: today,
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final id = await AppScope.of(context).markVaccineDose(
      childId: widget.child.id,
      doseKey: widget.dose.rule.key,
      givenOn: formatYmd(_date),
      note: note,
    );
    if (mounted) {
      Navigator.pop(context, SheetResult.saved(id, l.doseMark));
    }
  }

  Future<void> _unmark() async {
    final r = widget.dose.record!;
    await AppScope.of(context).deleteVaccineDose(r.id);
    if (mounted) Navigator.pop(context, SheetResult.deleted(r.id, ''));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = VaccineText(l);
    final d = widget.dose;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: LeoColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(text.doseTitle(d), style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(text.status(d), style: theme.textTheme.titleSmall),
        const SizedBox(height: 12),
        Text(l.doseProtects(d.info.protects)),
        if (d.info.note != null) ...[
          const SizedBox(height: 8),
          Text(d.info.note!, style: muted),
        ],
        if (d.rule.note != null) ...[
          const SizedBox(height: 8),
          Text(d.rule.note!, style: muted),
        ],
        const SizedBox(height: 20),
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l.doseGivenOn,
              suffixIcon: const Icon(Icons.calendar_today_rounded),
            ),
            child: Text(text.date(_date)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          decoration: InputDecoration(labelText: l.noteOptional),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _save,
          child: Text(d.record == null ? l.doseMark : l.save),
        ),
        if (d.record != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _unmark,
            style: TextButton.styleFrom(foregroundColor: LeoColors.coralText),
            child: Text(l.doseUnmark),
          ),
        ],
      ],
    );
  }
}

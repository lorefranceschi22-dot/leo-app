import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/leo_colors.dart';

/// Esito di un pannello: cosa è stato salvato o eliminato, per mostrare
/// il messaggio con "Annulla".
class SheetResult {
  const SheetResult.saved(this.id, this.label, {this.measurement = false})
    : deleted = false;
  const SheetResult.deleted(this.id, this.label, {this.measurement = false})
    : deleted = true;

  final String id;
  final String label;
  final bool deleted;
  final bool measurement;
}

/// Evita i salvataggi doppi: mentre un'azione è in corso, gli altri tocchi
/// vengono ignorati. Il database del browser risponde da un worker, quindi
/// due tocchi rapidi arriverebbero entrambi prima della chiusura del pannello.
mixin SingleSubmit<T extends StatefulWidget> on State<T> {
  bool _submitting = false;

  Future<void> submitOnce(Future<void> Function() action) async {
    if (_submitting) return;
    _submitting = true;
    try {
      await action();
    } finally {
      // Se il pannello si sta chiudendo resta bloccato: i tocchi durante
      // l'animazione di chiusura non devono ripetere il salvataggio.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
        _submitting = false;
      }
    }
  }
}

/// Apre un pannello dal basso, alto quanto serve e sopra la tastiera.
Future<SheetResult?> showEntrySheet(
  BuildContext context, {
  required Widget child,
}) => showModalBottomSheet<SheetResult>(
  context: context,
  // Sopra tutta l'app (anche la barra di navigazione e i messaggi).
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Colors.white,
  builder: (ctx) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: child,
    ),
  ),
);

/// Orario proposto: adesso se si guarda oggi, altrimenti la stessa ora
/// del giorno scelto (mai nel futuro).
DateTime defaultTimeFor(DateTime day, DateTime now) {
  final t = DateTime(day.year, day.month, day.day, now.hour, now.minute);
  return t.isAfter(now) ? now : t;
}

/// Titolo del pannello con icona colorata.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: LeoColors.navy),
        ),
        const SizedBox(width: 12),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
      ],
    ),
  );
}

/// Campo data e ora: un tocco apre data, poi ora. Mostra l'errore sotto.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.lastDate,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;
  final DateTime? lastDate;

  static final _fmt = DateFormat('EEE d MMM · HH:mm', 'it');

  Future<void> _pick(BuildContext context) async {
    final last = lastDate ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: value.isAfter(last) ? last : value,
      firstDate: DateTime(last.year - 3),
      lastDate: last,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null) return;
    onChanged(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _pick(context),
    borderRadius: BorderRadius.circular(4),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        suffixIcon: const Icon(Icons.schedule_rounded),
      ),
      child: Text(_fmt.format(value)),
    ),
  );
}

/// Pulsanti finali: Salva (grande) ed eventualmente Elimina.
class SheetActions extends StatelessWidget {
  const SheetActions({super.key, required this.onSave, this.onDelete});

  final VoidCallback? onSave;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Row(
        children: [
          if (onDelete != null) ...[
            IconButton(
              tooltip: l.delete,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              color: LeoColors.coralText,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: FilledButton(onPressed: onSave, child: Text(l.save)),
          ),
        ],
      ),
    );
  }
}

/// Legge un numero scritto all'italiana ("5,83") o all'inglese ("5.83").
double? parseDecimal(String s) =>
    double.tryParse(s.trim().replaceAll(',', '.'));

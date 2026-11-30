import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/app_scope.dart';
import '../../domain/child_age.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import 'file_output.dart';
import 'visit_report.dart';

enum _Period { week, month, custom }

/// Esporta il PDF per la visita pediatrica del bambino selezionato.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  _Period _period = _Period.week;
  late DateTime _from;
  late DateTime _to;
  final _questions = TextEditingController();
  bool _busy = false;

  static final _fmt = DateFormat('d MMM y', 'it');

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    _to = _today;
    _from = _to.subtract(const Duration(days: 6));
  }

  @override
  void dispose() {
    _questions.dispose();
    super.dispose();
  }

  void _setPeriod(_Period p) => setState(() {
    _period = p;
    _to = _today;
    if (p == _Period.week) _from = _to.subtract(const Duration(days: 6));
    if (p == _Period.month) _from = _to.subtract(const Duration(days: 29));
  });

  Future<void> _pick(bool start) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _from : _to,
      firstDate: DateTime(_today.year - 3),
      lastDate: _today,
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _from = picked;
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = picked;
        if (_from.isAfter(_to)) _from = _to;
      }
    });
  }

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final repo = AppScope.of(context);
    final child = AppScope.stateOf(context).selected!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      Future<pw.Font> font(String f) async =>
          pw.Font.ttf(await rootBundle.load('assets/fonts/$f'));
      final report = VisitReport(
        child: child,
        from: _from,
        to: _to,
        events: await repo.eventsBetween(child.id, _from, _to),
        measurements: await repo.measurementsOf(child.id),
        questions: [
          for (final q in _questions.text.split('\n'))
            if (q.trim().isNotEmpty) q.trim(),
        ],
        generatedAt: DateTime.now(),
      );
      final bytes = await VisitReportPdf(
        l,
        regular: await font('Inter-Regular.ttf'),
        bold: await font('Inter-SemiBold.ttf'),
      ).build(report);
      final name =
          'LEO_${child.name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_')}'
          '_${formatYmd(_to)}';
      await FileIo.current.save(name, 'pdf', bytes, mime: 'application/pdf');
      messenger.showSnackBar(
        SnackBar(content: Text(l.exportDone('$name.pdf'))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.exportTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(l.exportSubtitle, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            SegmentedButton<_Period>(
              segments: [
                ButtonSegment(value: _Period.week, label: Text(l.exportLast7)),
                ButtonSegment(
                  value: _Period.month,
                  label: Text(l.exportLast30),
                ),
                ButtonSegment(
                  value: _Period.custom,
                  label: Text(l.exportCustom),
                ),
              ],
              selected: {_period},
              showSelectedIcon: false,
              onSelectionChanged: (s) => _setPeriod(s.first),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final start in [true, false]) ...[
                  if (!start) const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _period == _Period.custom
                          ? () => _pick(start)
                          : null,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: start ? l.exportFrom : l.exportTo,
                          enabled: _period == _Period.custom,
                        ),
                        child: Text(_fmt.format(start ? _from : _to)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _questions,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: l.reportQuestions,
                hintText: l.exportQuestionsHint,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: LeoColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.exportPrivacy,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: LeoColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _busy ? null : _create,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_rounded),
              label: Text(l.exportCreate),
            ),
          ],
        ),
      ),
    );
  }
}

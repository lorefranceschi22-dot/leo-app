import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/app_scope.dart';
import '../../data/database.dart';
import '../../domain/child_age.dart';
import '../../domain/who/growth_series.dart';
import '../../domain/who/growth_standard.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/leo_colors.dart';
import '../../widgets/age_text.dart';
import '../../widgets/empty_state.dart';
import '../diario/sheets/measurement_sheet.dart';
import '../diario/sheets/sheet_common.dart';
import 'growth_chart.dart';

/// Crescita (PDF, sezione 8): un grafico per misura con le curve OMS,
/// storico e dettaglio al tocco (percentile solo lì, con spiegazione).
class CrescitaScreen extends StatefulWidget {
  const CrescitaScreen({super.key});

  @override
  State<CrescitaScreen> createState() => _CrescitaScreenState();
}

class _CrescitaScreenState extends State<CrescitaScreen> {
  GrowthIndicator _indicator = GrowthIndicator.weight;
  String? _childId;
  late Stream<List<Measurement>> _stream;

  static final _date = DateFormat('d MMM y', 'it');
  static final _n2 = NumberFormat('0.00', 'it');
  static final _n1 = NumberFormat('0.0', 'it');

  String _value(double v) => _indicator == GrowthIndicator.weight
      ? '${_n2.format(v)} kg'
      : '${_n1.format(v)} cm';

  Future<void> _add(String childId) async {
    final l = AppLocalizations.of(context);
    final repo = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final r = await showEntrySheet(
      context,
      child: MeasurementSheet(childId: childId, day: DateTime.now()),
    );
    if (r == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.savedWhat(r.label)),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () => repo.deleteMeasurement(r.id),
        ),
      ),
    );
  }

  Future<void> _details(Child child, GrowthPoint p) async {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labels = AgeLabels(l);
    final m = p.measurement;
    final birth = parseYmd(child.birthDate);
    final age = ageBetween(birth, m.measuredAt);
    final corrected = correctedAge(
      birth,
      child.gestationWeeks,
      child.gestationDays,
      m.measuredAt,
    );

    String headline;
    String? explain;
    if (p.percentile != null) {
      final pct = p.percentile!;
      final n = pct.round();
      if (pct < 1) {
        headline = l.percentileBelow1;
        explain = l.percentileExplainExtreme;
      } else if (pct > 99) {
        headline = l.percentileAbove99;
        explain = l.percentileExplainExtreme;
      } else {
        headline = l.percentileAbout(n);
        explain = l.percentileExplain(n);
      }
    } else if (p.ageDays == null) {
      headline = l.percentileBeforeTerm;
    } else if (!p.onCurve) {
      headline = l.percentileBeyond;
    } else {
      headline = l.percentileNoSex;
    }

    final edit = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_value(p.value), style: theme.textTheme.headlineSmall),
              Text(
                _date.format(m.measuredAt),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: LeoColors.textSecondary,
                ),
              ),
              if (age != null) Text(l.ageAt(labels.age(age))),
              if (corrected != null)
                Text(l.ageCorrected(labels.age(corrected))),
              const SizedBox(height: 16),
              Text(headline, style: theme.textTheme.titleMedium),
              if (explain != null) ...[
                const SizedBox(height: 8),
                Text(explain, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 8),
              Text(
                l.percentileCaution,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: LeoColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l.edit),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l.close),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (edit == true && mounted) {
      await showEntrySheet(
        context,
        child: MeasurementSheet(
          childId: child.id,
          day: m.measuredAt,
          measurement: m,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final child = AppScope.stateOf(context).selected;
    if (child == null) return const SizedBox.shrink();
    if (child.id != _childId) {
      _childId = child.id;
      _stream = AppScope.of(context).watchMeasurements(child.id);
    }
    final small = theme.textTheme.bodySmall?.copyWith(
      color: LeoColors.textSecondary,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.crescitaTitle),
        actions: [
          IconButton(
            tooltip: l.crescitaAdd,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _add(child.id),
          ),
        ],
      ),
      body: StreamBuilder<List<Measurement>>(
        stream: _stream,
        builder: (context, snap) {
          if (!snap.hasData) return const SizedBox.shrink();
          final series = GrowthSeries.of(child, snap.data!, _indicator);
          final notices = [
            if (!series.hasSex) l.crescitaNoSex,
            if (series.usesCorrectedAge) l.crescitaCorrected,
            if (series.anyBeforeTerm) l.crescitaBeforeTerm,
            if (series.anyBeyondStandard) l.crescitaBeyond,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              SegmentedButton<GrowthIndicator>(
                segments: [
                  ButtonSegment(
                    value: GrowthIndicator.weight,
                    label: Text(l.crescitaWeight),
                  ),
                  ButtonSegment(
                    value: GrowthIndicator.length,
                    label: Text(l.crescitaLength),
                  ),
                  ButtonSegment(
                    value: GrowthIndicator.head,
                    label: Text(l.crescitaHead),
                  ),
                ],
                selected: {_indicator},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _indicator = s.first),
              ),
              const SizedBox(height: 16),
              if (series.points.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Column(
                    children: [
                      EmptyState(
                        icon: Icons.insights_rounded,
                        message: l.crescitaEmptyIndicator,
                        color: LeoColors.growth,
                      ),
                      FilledButton.icon(
                        onPressed: () => _add(child.id),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l.crescitaAdd),
                      ),
                    ],
                  ),
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    child: GrowthChart(
                      series: series,
                      indicator: _indicator,
                      sex: child.sex,
                      monthsLabel: l.crescitaAxisMonths,
                      onPointTap: (p) => _details(child, p),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final n in notices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(n, style: theme.textTheme.bodyMedium),
                  ),
                if (series.hasSex) Text(l.crescitaLegend, style: small),
                const SizedBox(height: 4),
                Text(l.crescitaDisclaimer, style: small),
                Text(l.crescitaSource(WhoStandard.source), style: small),
                const SizedBox(height: 16),
                Text(l.crescitaHistory, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (final (i, p) in series.points.reversed.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          title: Text(_value(p.value)),
                          subtitle: Text(
                            _date.format(p.measurement.measuredAt),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _details(child, p),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

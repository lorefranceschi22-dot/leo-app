import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/who/growth_series.dart';
import '../../domain/who/growth_standard.dart';
import '../../theme/leo_colors.dart';

/// Grafico di un indicatore: linee dei percentili OMS (se il sesso è noto)
/// e i punti misurati, senza linee che li uniscano (nessun valore inventato
/// tra una misura e l'altra).
class GrowthChart extends StatelessWidget {
  const GrowthChart({
    super.key,
    required this.series,
    required this.indicator,
    required this.sex,
    required this.onPointTap,
    this.monthsLabel = 'mesi',
  });

  final GrowthSeries series;
  final GrowthIndicator indicator;
  final Sex? sex;
  final ValueChanged<GrowthPoint> onPointTap;
  final String monthsLabel;

  static const _lineColors = {
    3: LeoColors.lavender,
    15: Color(0xFF9DE3DD),
    50: LeoColors.tealText,
    85: Color(0xFF9DE3DD),
    97: LeoColors.lavender,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plotted = series.points.where((p) => p.onCurve).toList();

    // Asse x: almeno 3 mesi, fino a 2 mesi oltre l'ultima misura, max 24.
    final lastMonths = plotted.isEmpty
        ? 0.0
        : daysToMonths(plotted.map((p) => p.ageDays!).reduce(math.max));
    final maxX = (lastMonths.ceil() + 2).clamp(3, 24).toDouble();
    final maxDay = math.min(WhoStandard.maxDay, (maxX * 30.4375).round());

    final curves = <int, List<FlSpot>>{};
    if (sex != null) {
      for (final c in WhoStandard.centiles) {
        final z = WhoStandard.zOfCentile(c);
        curves[c] = [
          for (var d = 0; d <= maxDay; d += 7)
            FlSpot(
              daysToMonths(d),
              WhoStandard.lms(indicator, sex!, d)!.valueAt(z),
            ),
          FlSpot(
            daysToMonths(maxDay),
            WhoStandard.lms(indicator, sex!, maxDay)!.valueAt(z),
          ),
        ];
      }
    }
    final pointSpots = [
      for (final p in plotted) FlSpot(daysToMonths(p.ageDays!), p.value),
    ];

    final ys = [
      ...curves.values.expand((l) => l.map((s) => s.y)),
      ...pointSpots.map((s) => s.y),
    ];
    if (ys.isEmpty) return const SizedBox.shrink();
    final rawMin = ys.reduce(math.min), rawMax = ys.reduce(math.max);
    final pad = math.max((rawMax - rawMin) * 0.08, 0.5);
    final minY = (rawMin - pad).floorToDouble();
    final maxY = (rawMax + pad).ceilToDouble();
    final yStep = _niceStep(maxY - minY);
    final unit = indicator == GrowthIndicator.weight ? 'kg' : 'cm';

    final bars = [
      for (final c in WhoStandard.centiles)
        if (curves[c] != null)
          LineChartBarData(
            spots: curves[c]!,
            isCurved: true,
            barWidth: c == 50 ? 2 : 1.5,
            color: _lineColors[c],
            dotData: const FlDotData(show: false),
          ),
      LineChartBarData(
        spots: pointSpots,
        barWidth: 0,
        color: Colors.transparent,
        dotData: FlDotData(
          getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
            radius: 6,
            color: LeoColors.coral,
            strokeWidth: 2,
            strokeColor: LeoColors.navy,
          ),
        ),
      ),
    ];
    final pointsBar = bars.length - 1;

    return AspectRatio(
      aspectRatio: 1.1,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          lineBarsData: bars,
          gridData: FlGridData(
            horizontalInterval: yStep,
            verticalInterval: maxX <= 6 ? 1 : 3,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: LeoColors.outline, strokeWidth: 1),
            getDrawingVerticalLine: (_) =>
                const FlLine(color: LeoColors.outline, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              axisNameWidget: Text(unit, style: theme.textTheme.labelSmall),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: yStep,
                // fl_chart etichetta anche i bordi: solo i multipli del passo,
                // altrimenti es. "72" si sovrappone a "70".
                getTitlesWidget: (v, meta) => !_onStep(v, yStep)
                    ? const SizedBox.shrink()
                    : SideTitleWidget(
                        meta: meta,
                        child: Text(
                          _fmt(v),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: LeoColors.textSecondary,
                          ),
                        ),
                      ),
              ),
            ),
            bottomTitles: AxisTitles(
              axisNameWidget: Text(
                monthsLabel,
                style: theme.textTheme.labelSmall,
              ),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: maxX <= 6 ? 1 : 3,
                getTitlesWidget: (v, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    v.toStringAsFixed(0),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: LeoColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            handleBuiltInTouches: false,
            touchSpotThreshold: 24,
            touchCallback: (event, response) {
              if (event is! FlTapUpEvent) return;
              final hit = response?.lineBarSpots
                  ?.where((s) => s.barIndex == pointsBar)
                  .firstOrNull;
              if (hit != null) onPointTap(plotted[hit.spotIndex]);
            },
          ),
        ),
      ),
    );
  }

  static double _niceStep(double range) {
    for (final s in [0.5, 1.0, 2.0, 5.0, 10.0]) {
      if (range / s <= 8) return s;
    }
    return 20;
  }

  static bool _onStep(double v, double step) =>
      ((v / step) - (v / step).roundToDouble()).abs() < 1e-6;

  static String _fmt(double v) => v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(1).replaceAll('.', ',');
}

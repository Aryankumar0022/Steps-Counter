import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../core/widgets/metric_card.dart';
import '../../../database/models/app_settings.dart';
import '../../../database/models/daily_step_record.dart';
import '../../analytics/domain/analytics_calculator.dart';
import '../domain/trend_range.dart';

class TrendsScreen extends ConsumerWidget {
  const TrendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(selectedTrendRangeProvider);
    final records = ref.watch(trendRecordsProvider(range));
    final settings =
        ref.watch(settingsControllerProvider).valueOrNull ??
        AppSettings.defaults();
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            sliver: SliverList.list(
              children: [
                Text(
                  'Trends',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 20),
                SegmentedButton<TrendRange>(
                  segments: TrendRange.values
                      .map(
                        (value) => ButtonSegment(
                          value: value,
                          label: Text(value.label),
                        ),
                      )
                      .toList(),
                  selected: {range},
                  onSelectionChanged: (selection) =>
                      ref.read(selectedTrendRangeProvider.notifier).state =
                          selection.first,
                ),
                const SizedBox(height: 24),
                records.when(
                  data: (items) => _TrendContent(
                    range: range,
                    records: items,
                    settings: settings,
                  ),
                  loading: () => const SizedBox(
                    height: 260,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => const _TrendError(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendContent extends StatelessWidget {
  const _TrendContent({
    required this.range,
    required this.records,
    required this.settings,
  });

  final TrendRange range;
  final List<DailyStepRecord> records;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final totalSteps = records.fold<int>(
      0,
      (total, item) => total + item.steps,
    );
    final metrics = const AnalyticsCalculator().calculate(
      steps: totalSteps,
      settings: settings,
    );
    return Column(
      children: [
        ChartCard(
          title: 'Steps',
          child: _StepsChart(records: records, range: range),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            MetricCard(
              icon: Icons.directions_walk,
              label: '${range.label} steps',
              value: AppFormatters.steps(totalSteps),
            ),
            MetricCard(
              icon: Icons.local_fire_department_outlined,
              label: 'Calories',
              value: AppFormatters.calories(metrics.calories),
            ),
            MetricCard(
              icon: Icons.route_outlined,
              label: 'Distance',
              value: AppFormatters.distance(metrics),
            ),
            MetricCard(
              icon: Icons.timer_outlined,
              label: 'Walking time',
              value: AppFormatters.duration(metrics.walkingTime),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepsChart extends StatelessWidget {
  const _StepsChart({required this.records, required this.range});
  final List<DailyStepRecord> records;
  final TrendRange range;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (records.isEmpty) {
      return const Center(
        child: Text('Your walking history will appear here.'),
      );
    }
    final maxSteps = records
        .map((record) => record.steps)
        .reduce((current, next) => current > next ? current : next);
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: (maxSteps == 0 ? 1 : maxSteps * 1.2).toDouble(),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: records.length > 1,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= records.length) {
                  return const SizedBox.shrink();
                }
                if (!_shouldShowLabel(index, records.length)) {
                  return const SizedBox.shrink();
                }
                final day = records[index].day;
                final label = range == TrendRange.week
                    ? day.weekdayShort
                    : day.dayMonth;
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipRoundedRadius: 12,
            getTooltipItems: (spots) => spots.map((spot) {
              final index = spot.x.toInt();
              final day = index >= 0 && index < records.length
                  ? records[index].day
                  : DateTime.now();
              return LineTooltipItem(
                '${day.dayMonth}\n${AppFormatters.steps(spot.y.toInt())} steps',
                TextStyle(
                  color: colors.onInverseSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            preventCurveOverShooting: true,
            color: AppColors.chartLine,
            barWidth: 3.5,
            dotData: FlDotData(
              show: records.length <= 14,
              getDotPainter: (spot, percent, bar, index) =>
                  FlDotCirclePainter(
                    radius: 4,
                    color: AppColors.chartDot,
                    strokeWidth: 2,
                    strokeColor: colors.surface,
                  ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.chartFill,
            ),
            spots: [
              for (var index = 0; index < records.length; index++)
                FlSpot(index.toDouble(), records[index].steps.toDouble()),
            ],
          ),
        ],
      ),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  bool _shouldShowLabel(int index, int total) {
    if (total <= 7) return true;
    if (total <= 14) return index.isEven;
    // Monthly: show every 5th day + last
    return index % 5 == 0 || index == total - 1;
  }
}

class _TrendError extends StatelessWidget {
  const _TrendError();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 200,
    child: Center(child: Text('History is unavailable right now.')),
  );
}

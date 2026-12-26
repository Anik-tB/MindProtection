import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../ai_coach/presentation/viewmodels/smart_insights_provider.dart';
import '../../../blocking/data/services/android_blocking_service.dart';
import '../../../blocking/presentation/views/app_blocker_view.dart';
import '../../../focus/presentation/viewmodels/focus_timer_notifier.dart';
import '../../../focus/presentation/views/subject_focus_breakdown_card.dart';
import '../../../habits/presentation/viewmodels/habit_notifier.dart';
import '../../../wellbeing/presentation/viewmodels/wellbeing_notifier.dart';
import '../../domain/progress_stats.dart';
import '../viewmodels/screen_time_provider.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class AnalyticsView extends ConsumerWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final sessions = ref.watch(focusSessionListProvider).value ?? const [];
    final stats = ProgressStats(
      sessions: sessions,
      habits: ref.watch(habitListNotifierProvider).value ?? const [],
      logs: ref.watch(wellbeingHistoryProvider).value ?? const [],
      now: now,
    );
    final week = stats.lastWeek;
    final total = week.fold(0, (a, b) => a + b);
    final change = stats.weekChange;
    final weeks = stats.weeklyMinutes(8);

    return ListView(padding: const EdgeInsets.fromLTRB(20, 2, 20, 145), children: [
      LiquidGlassPanel(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (label, value) in [
            ('Last 7 days', duration(total)),
            ('A day', duration((total / 7).round())),
            ('Days with focus', '${stats.activeDays} of 7'),
          ])
            Expanded(
              child: Column(children: [
                Text(value, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      PanelGroup(
        title: 'Focus minutes, last 7 days',
        hint: change == null
            ? null
            : change == 0
                ? 'As much as in the 7 days before.'
                : '${change.abs()}% ${change > 0 ? 'more' : 'less'} than in the 7 days before.',
        children: [
          MinutesChart(
            values: week,
            labels: [for (var i = 6; i >= 0; i--) _weekdays[DateTime(now.year, now.month, now.day - i).weekday - 1]],
          ),
        ],
      ),
      const SizedBox(height: 14),
      PanelGroup(title: 'Focus minutes, last 8 weeks', children: [
        MinutesChart(
          values: weeks,
          labels: [for (var i = 7; i >= 0; i--) i == 0 ? 'now' : '-$i'],
        ),
      ]),
      const SizedBox(height: 14),
      PanelGroup(title: 'What stands out', children: [
        for (final card in ref.watch(smartInsightsProvider))
          SettingLink(icon: card.icon, color: card.color, title: card.title, subtitle: card.description),
      ]),
      const SizedBox(height: 14),
      SubjectFocusBreakdownCard(sessions: sessions),
      const SizedBox(height: 14),
      _ActivityGrid(stats.activity(35)),
      const SizedBox(height: 14),
      const _ScreenTimePanel(),
    ]);
  }
}

/// Bars for minutes. The value is written above each bar and read out as text.
class MinutesChart extends StatelessWidget {
  const MinutesChart({super.key, required this.values, required this.labels});

  final List<int> values;
  final List<String> labels;

  static double _step(int highest) {
    for (final step in const [10, 15, 30, 60, 120, 300, 600, 1200]) {
      if (highest / step <= 4) return step.toDouble();
    }
    return (highest / 4).ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final highest = values.fold(0, max);
    if (highest == 0) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: 18), child: Text('No focus sessions in this time.'));
    }
    final step = _step(highest);
    final small = TextStyle(fontSize: 11, color: AppTheme.textSecondary);
    AxisTitles none() => const AxisTitles(sideTitles: SideTitles(showTitles: false));
    return Semantics(
      label: [for (final (i, v) in values.indexed) '${labels[i]}: $v minutes'].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: SizedBox(
          height: 180,
          child: BarChart(BarChartData(
            maxY: (highest / step).ceil() * step,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: step,
              getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.border, strokeWidth: 1),
            ),
            barTouchData: BarTouchData(
              enabled: false,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => Colors.transparent,
                tooltipPadding: EdgeInsets.zero,
                tooltipMargin: 2,
                getTooltipItem: (_, _, rod, _) => BarTooltipItem('${rod.toY.round()}', small),
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: none(),
              rightTitles: none(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: step,
                  reservedSize: 38,
                  getTitlesWidget: (value, _) => Text('${value.round()}', style: small),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (value, _) =>
                      Padding(padding: const EdgeInsets.only(top: 6), child: Text(labels[value.toInt()], style: small)),
                ),
              ),
            ),
            barGroups: [
              for (final (i, value) in values.indexed)
                BarChartGroupData(
                  x: i,
                  showingTooltipIndicators: value > 0 ? const [0] : const [],
                  barRods: [
                    BarChartRodData(
                      toY: value.toDouble(),
                      color: AppTheme.primary,
                      width: 18,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ],
                ),
            ],
          )),
        ),
      ),
    );
  }
}

class _ActivityGrid extends StatelessWidget {
  const _ActivityGrid(this.days);
  final List<({DateTime day, int count})> days;

  Color _color(int count) => count == 0
      ? AppTheme.surfaceTint
      : AppTheme.primary.withValues(alpha: switch (count) { 1 => 0.35, 2 => 0.55, 3 || 4 => 0.75, _ => 1 });

  @override
  Widget build(BuildContext context) => PanelGroup(
        title: 'The last five weeks',
        hint: 'Each square is a day: focus sessions, habits done and calm minutes.',
        children: [
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 1.7,
            children: [
              for (final d in days)
                Tooltip(
                  message: '${d.day.day}.${d.day.month}.: ${d.count} ${d.count == 1 ? 'thing' : 'things'} done',
                  triggerMode: TooltipTriggerMode.tap,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _color(d.count), borderRadius: BorderRadius.circular(5)),
                    child: Text('${d.day.day}',
                        style: TextStyle(fontSize: 11, color: d.count >= 3 ? AppTheme.onPrimary : AppTheme.textPrimary)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      );
}

class _ScreenTimePanel extends ConsumerWidget {
  const _ScreenTimePanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(blockerRightsProvider).value?.usage ?? false;
    final apps = [...?ref.watch(screenTimeProvider).value]..sort((a, b) => b.usageMinutes - a.usageMinutes);
    final total = apps.fold(0, (sum, app) => sum + app.usageMinutes);
    return PanelGroup(
      title: 'Screen time today',
      action: apps.isEmpty ? null : Text(duration(total)),
      hint: allowed ? null : 'Android has to allow MindProtection to see how long apps are used.',
      children: [
        if (!allowed)
          OutlinedButton(
            onPressed: () async {
              await AndroidBlockingService.requestUsageStatsPermission();
              ref
                ..invalidate(blockerRightsProvider)
                ..invalidate(screenTimeProvider);
            },
            child: const Text('Allow it in the settings'),
          )
        else if (apps.isEmpty)
          const Text('Nothing measured yet today.'),
        for (final app in apps.take(8))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [Expanded(child: Text(app.appName)), Text(duration(app.usageMinutes))]),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: apps.first.usageMinutes == 0 ? 0 : app.usageMinutes / apps.first.usageMinutes,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                backgroundColor: AppTheme.surfaceTint,
              ),
            ]),
          ),
        const SizedBox(height: 6),
      ],
    );
  }
}

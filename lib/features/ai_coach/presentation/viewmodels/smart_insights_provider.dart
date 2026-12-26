import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../dashboard/domain/progress_stats.dart';
import '../../../focus/presentation/viewmodels/focus_timer_notifier.dart';
import '../../../recovery/domain/trigger_stats.dart';
import '../../../recovery/presentation/viewmodels/recovery_notifier.dart';
import '../../../wellbeing/presentation/viewmodels/wellbeing_notifier.dart';

class InsightCardModel {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final double progress;
  final String valueText;

  const InsightCardModel({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.progress = 0.0,
    required this.valueText,
  });
}

/// Short observations from the last weeks. Each one names what it rests on, and
/// there is none where too little was logged.
final smartInsightsProvider = Provider.autoDispose<List<InsightCardModel>>((ref) {
  final logs = ref.watch(wellbeingHistoryProvider).value ?? const [];
  final stats = ProgressStats(
    sessions: ref.watch(focusSessionListProvider).value ?? const [],
    logs: logs,
    now: DateTime.now(),
  );
  final goal = ref.watch(appSettingsProvider).waterGoalLiters;
  final streak = ref.watch(recoveryNotifierProvider).value?.currentStreakDays ?? 0;
  final triggers = TriggerStats(ref.watch(recoveryEventsProvider).value ?? const []);
  final cards = <InsightCardModel>[];

  final best = stats.bestTime(28);
  if (best != null) {
    cards.add(InsightCardModel(
      title: 'Your best time',
      description: '${best.share}% of your focus minutes in the last four weeks were in the ${best.name}. '
          'Plan difficult work there.',
      icon: Icons.wb_twilight_rounded,
      color: const Color(0xFF00F5A0),
      valueText: '${best.minutes} min',
    ));
  }

  final sleep = stats.sleepAndFocus();
  if (sleep != null) {
    final more = sleep.rested >= sleep.short;
    cards.add(InsightCardModel(
      title: 'Sleep and focus',
      description: 'After at least 7 hours of sleep you focused ${sleep.rested.round()} minutes a day on average, after '
          'less ${sleep.short.round()} minutes (${sleep.days} days). ${more ? 'Sleep seems to help you.' : 'No advantage of long nights so far.'}',
      icon: Icons.nightlight_round,
      color: const Color(0xFF00D4FF),
      valueText: '${sleep.rested.round()} / ${sleep.short.round()} min',
    ));
  }

  final risky = triggers.riskyHours;
  if (risky != null) {
    cards.add(InsightCardModel(
      title: 'Risky hours',
      description: '${risky.count} of ${triggers.events.length} difficult moments came between ${risky.from}:00 and '
          '${risky.to}:00. A blocking schedule for this time could help.',
      icon: Icons.schedule_rounded,
      color: const Color(0xFFFF7675),
      valueText: '${risky.from}–${risky.to} h',
    ));
  }

  final withWater = logs.where((l) => l.waterIntakeLiters > 0 && DateTime.now().difference(l.date).inDays < 7).toList();
  if (withWater.isNotEmpty) {
    final average = withWater.fold(0.0, (sum, l) => sum + l.waterIntakeLiters) / withWater.length;
    cards.add(InsightCardModel(
      title: 'Water',
      description: '${withWater.length == 1 ? 'On the one day' : 'On the ${withWater.length} days'} that you logged this week you drank '
          '${average.toStringAsFixed(1)} l on average. Your goal is ${goal.toStringAsFixed(1)} l.',
      icon: Icons.water_drop_rounded,
      color: const Color(0xFF3399FF),
      progress: (average / goal).clamp(0.0, 1.0),
      valueText: '${average.toStringAsFixed(1)} l',
    ));
  }

  final next = nextMilestone(streak);
  cards.add(InsightCardModel(
    title: 'Next milestone',
    description: '${next - streak} more ${next - streak == 1 ? 'day' : 'days'} to $next days of recovery.',
    icon: Icons.emoji_events_rounded,
    color: const Color(0xFFFFB800),
    progress: (streak / next).clamp(0.0, 1.0),
    valueText: '$streak / $next days',
  ));

  if (cards.length < 2) {
    cards.add(const InsightCardModel(
      title: 'More to come',
      description: 'Finish a few focus sessions and log sleep, water and mood in the evening. Then patterns appear here.',
      icon: Icons.lightbulb_outline_rounded,
      color: Colors.pinkAccent,
      valueText: 'Getting started',
    ));
  }
  return cards;
});

int nextMilestone(int streak) {
  for (final mark in const [3, 7, 14, 30, 60, 90, 180, 365]) {
    if (streak < mark) return mark;
  }
  return (streak ~/ 365 + 1) * 365;
}

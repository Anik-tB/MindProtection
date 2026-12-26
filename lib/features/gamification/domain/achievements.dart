import 'package:flutter/material.dart';

import '../../../core/sync/synced_store.dart';
import '../../focus/data/models/focus_session_model.dart';
import '../../habits/data/habit_math.dart';
import '../../habits/data/models/habit_model.dart';
import '../../wellbeing/data/models/wellbeing_model.dart';

/// Everything that achievements look at.
class Progress {
  Progress({
    required List<FocusSessionModel> sessions,
    required List<HabitModel> habits,
    required List<WellbeingLogModel> logs,
    required this.recoveryBest,
    required this.level,
    required this.waterGoal,
    required this.hasPin,
    required DateTime now,
  })  : sessions = sessions.where((s) => s.isCompleted).length,
        focusMinutes = sessions.where((s) => s.isCompleted).fold(0, (sum, s) => sum + s.durationMinutes),
        deepSessions = sessions.where((s) => s.isCompleted && s.isDeepFocus).length,
        bestHabitStreak = habits.fold(0, (best, h) {
          final longest = HabitMath(h.completionHistory ?? const []).longestStreak();
          return longest > best ? longest : best;
        }),
        mindfulMinutes = logs.fold(0, (sum, l) => sum + l.mindfulMinutes),
        waterDays = longestRun([
          for (final l in logs)
            if (l.waterIntakeLiters >= waterGoal) l.date,
        ]);

  final int sessions, focusMinutes, deepSessions, bestHabitStreak, mindfulMinutes, waterDays;
  final int recoveryBest, level;
  final double waterGoal;
  final bool hasPin;

  /// The most days in a row among [days].
  static int longestRun(List<DateTime> days) {
    final sorted = [...days]..sort();
    var best = 0, run = 0;
    DateTime? last;
    for (final day in sorted) {
      final gap = last == null ? 0 : daysBetween(last, day);
      if (last != null && gap == 0) continue;
      run = gap == 1 ? run + 1 : 1;
      if (run > best) best = run;
      last = day;
    }
    return best;
  }
}

class Achievement {
  const Achievement(this.id, this.title, this.text, this.icon, this.goal, this.xp, this.coins, this.count);

  final String id;
  final String title;
  final String text;
  final IconData icon;
  final int goal;
  final int xp;
  final int coins;
  final int Function(Progress p) count;

  bool isReached(Progress p) => count(p) >= goal;
}

/// The ids stay the same as in version 1.0, so claimed ones stay claimed.
final kAchievements = [
  Achievement('focus_scout', 'First session', 'Finish a focus session', Icons.timer_rounded, 1, 50, 25, (p) => p.sessions),
  Achievement('badge_focus_pioneer', 'Ten deep sessions', 'Finish ten sessions with Deep Focus', Icons.psychology_rounded, 10, 400, 80, (p) => p.deepSessions),
  Achievement('focus_hours_25', '25 hours', 'Focus for 25 hours in total', Icons.hourglass_full_rounded, 1500, 500, 120, (p) => p.focusMinutes),
  Achievement('focus_hours_100', '100 hours', 'Focus for 100 hours in total', Icons.workspace_premium_rounded, 6000, 1500, 400, (p) => p.focusMinutes),
  Achievement('habit_starter', 'Three days in a row', 'Keep one habit for three days', Icons.spa_rounded, 3, 75, 30, (p) => p.bestHabitStreak),
  Achievement('streak_protector', 'One week', 'Keep one habit for seven days', Icons.local_fire_department_rounded, 7, 200, 60, (p) => p.bestHabitStreak),
  Achievement('habit_30', 'One month', 'Keep one habit for 30 days', Icons.auto_awesome_rounded, 30, 800, 200, (p) => p.bestHabitStreak),
  Achievement('badge_bronze_7', '7 days free', 'Seven days of recovery', Icons.shield_rounded, 7, 250, 50, (p) => p.recoveryBest),
  Achievement('badge_sovereign_30', '30 days free', 'Thirty days of recovery', Icons.military_tech_rounded, 30, 1000, 200, (p) => p.recoveryBest),
  Achievement('recovery_90', '90 days free', 'Ninety days of recovery', Icons.diamond_rounded, 90, 2500, 500, (p) => p.recoveryBest),
  Achievement('badge_zen_master', '50 calm minutes', 'Breathe or meditate for 50 minutes in total', Icons.self_improvement_rounded, 50, 300, 60, (p) => p.mindfulMinutes),
  Achievement('badge_hydration_hero', 'Enough water', 'Reach your water goal on three days in a row', Icons.water_drop_rounded, 3, 200, 40, (p) => p.waterDays),
  Achievement('level_10', 'Level 10', 'Reach level 10', Icons.trending_up_rounded, 10, 500, 150, (p) => p.level),
  Achievement('badge_fortress_architect', 'Locked', 'Set a PIN', Icons.lock_rounded, 1, 100, 20, (p) => p.hasPin ? 1 : 0),
];

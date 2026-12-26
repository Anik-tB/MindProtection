import '../../../core/sync/synced_store.dart';
import '../../focus/data/models/focus_session_model.dart';
import '../../habits/data/habit_math.dart';
import '../../habits/data/models/habit_model.dart';
import '../../wellbeing/data/models/wellbeing_model.dart';

/// Numbers for the dashboard and the insights. All of them come from what was
/// logged; where there is nothing to compare, the result is null.
class ProgressStats {
  ProgressStats({required List<FocusSessionModel> sessions, this.habits = const [], this.logs = const [], required this.now})
      : sessions = sessions.where((s) => s.isCompleted).toList();

  final List<FocusSessionModel> sessions;
  final List<HabitModel> habits;
  final List<WellbeingLogModel> logs;
  final DateTime now;

  /// Focus minutes on the day that was [daysAgo] days before today.
  int minutesOn(int daysAgo) => sessions
      .where((s) => daysBetween(s.startTime, now) == daysAgo)
      .fold(0, (sum, s) => sum + s.durationMinutes);

  int get minutesToday => minutesOn(0);

  /// The last seven days, oldest first.
  List<int> get lastWeek => [for (var i = 6; i >= 0; i--) minutesOn(i)];

  int _sum(int fromDaysAgo, int length) =>
      [for (var i = fromDaysAgo; i < fromDaysAgo + length; i++) minutesOn(i)].fold(0, (a, b) => a + b);

  /// Change in percent against the seven days before.
  int? get weekChange {
    final before = _sum(7, 7);
    return before == 0 ? null : ((_sum(0, 7) - before) * 100 / before).round();
  }

  /// Minutes in each of the last [weeks] times seven days, oldest first.
  List<int> weeklyMinutes(int weeks) => [for (var i = weeks - 1; i >= 0; i--) _sum(i * 7, 7)];

  /// On how many of the last seven days there was a focus session.
  int get activeDays => lastWeek.where((m) => m > 0).length;

  int habitsDoneOn(DateTime day) =>
      habits.where((h) => (h.completionHistory ?? const []).any((d) => daysBetween(d, day) == 0)).length;

  /// 0 to 100: how much of today's focus goal is reached and, when there are
  /// daily habits, how many of them are done.
  int focusScore(int goalMinutes) {
    final focus = goalMinutes <= 0 ? 0.0 : (minutesToday / goalMinutes).clamp(0.0, 1.0);
    final daily = habits.where((h) => (h.timesPerWeek ?? 7) == 7).toList();
    if (daily.isEmpty) return (focus * 100).round();
    final done = daily.where((h) => HabitMath(h.completionHistory ?? const []).isDoneOn(now)).length / daily.length;
    return ((focus * 0.6 + done * 0.4) * 100).round();
  }

  /// Sessions, habits and mindful minutes for each of the last [days] days, oldest first.
  List<({DateTime day, int count})> activity(int days) => [
        for (var i = days - 1; i >= 0; i--)
          () {
            final day = DateTime(now.year, now.month, now.day - i);
            final count = sessions.where((s) => daysBetween(s.startTime, day) == 0).length +
                habitsDoneOn(day) +
                logs.where((l) => daysBetween(l.date, day) == 0 && l.mindfulMinutes > 0).length;
            return (day: day, count: count);
          }(),
      ];

  /// The part of the day with the most focus minutes in the last [days] days.
  ({String name, int minutes, int share})? bestTime(int days) {
    const names = ['night (0–6)', 'morning (6–12)', 'afternoon (12–18)', 'evening (18–24)'];
    final parts = [0, 0, 0, 0];
    for (final s in sessions.where((s) => daysBetween(s.startTime, now) < days)) {
      parts[s.startTime.hour ~/ 6] += s.durationMinutes;
    }
    final total = parts.fold(0, (a, b) => a + b);
    if (total == 0) return null;
    var best = 0;
    for (var i = 1; i < 4; i++) {
      if (parts[i] > parts[best]) best = i;
    }
    return (name: names[best], minutes: parts[best], share: (parts[best] * 100 / total).round());
  }

  /// Average focus minutes after at least seven hours of sleep and after less.
  /// Null with fewer than [least] days on either side: that would say nothing.
  ({double rested, double short, int days})? sleepAndFocus({int least = 3}) {
    final rested = <int>[], short = <int>[];
    for (final log in logs.where((l) => l.sleepDurationHours > 0)) {
      final minutes = sessions
          .where((s) => daysBetween(s.startTime, log.date) == 0)
          .fold(0, (sum, s) => sum + s.durationMinutes);
      (log.sleepDurationHours >= 7 ? rested : short).add(minutes);
    }
    if (rested.length < least || short.length < least) return null;
    double average(List<int> list) => list.reduce((a, b) => a + b) / list.length;
    return (rested: average(rested), short: average(short), days: rested.length + short.length);
  }
}

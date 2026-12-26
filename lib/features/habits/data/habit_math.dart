import '../../../core/sync/synced_store.dart';

/// Works out streaks from the days on which a habit was done.
class HabitMath {
  HabitMath(Iterable<DateTime> history, {int timesPerWeek = 7})
      : days = history.map(_number).toSet(),
        perWeek = timesPerWeek.clamp(1, 7);

  /// Each calendar day as one number, so that days can be counted.
  final Set<int> days;
  final int perWeek;

  static int _number(DateTime day) => DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ 86400000;

  /// Monday is the first day. 1 January 1970 was a Thursday.
  static int _week(int day) => (day + 3) ~/ 7;

  bool isDoneOn(DateTime day) => days.contains(_number(day));

  int doneInWeekOf(DateTime day) {
    final week = _week(_number(day));
    return days.where((d) => _week(d) == week).length;
  }

  /// Days in a row for a daily habit, weeks in a row for one with fewer days.
  /// Today (or this week) does not break the streak while it is still open.
  int currentStreak(DateTime now) => perWeek == 7 ? _daysBack(_number(now)) : _weeksBack(_week(_number(now)));

  int _daysBack(int today) {
    var day = days.contains(today) ? today : today - 1;
    var count = 0;
    while (days.contains(day)) {
      count++;
      day--;
    }
    return count;
  }

  Map<int, int> get _byWeek {
    final result = <int, int>{};
    for (final day in days) {
      result.update(_week(day), (n) => n + 1, ifAbsent: () => 1);
    }
    return result;
  }

  int _weeksBack(int thisWeek) {
    final byWeek = _byWeek;
    bool reached(int week) => (byWeek[week] ?? 0) >= perWeek;
    var week = reached(thisWeek) ? thisWeek : thisWeek - 1;
    var count = 0;
    while (reached(week)) {
      count++;
      week--;
    }
    return count;
  }

  int longestStreak() {
    final marks = perWeek == 7
        ? (days.toList()..sort())
        : (_byWeek.entries.where((e) => e.value >= perWeek).map((e) => e.key).toList()..sort());
    var best = 0, run = 0;
    int? last;
    for (final mark in marks) {
      run = last != null && mark == last + 1 ? run + 1 : 1;
      if (run > best) best = run;
      last = mark;
    }
    return best;
  }

  /// Part of the last [length] days (today included) on which it was done, 0 to 1,
  /// compared with what was planned.
  double rate(DateTime now, int length) {
    final today = _number(now);
    final done = days.where((d) => d > today - length && d <= today).length;
    final planned = length * perWeek / 7;
    return planned == 0 ? 0 : (done / planned).clamp(0.0, 1.0);
  }
}

/// Consecutive days with any activity, for the streaks of the whole app.
///
/// Returns the new streak and how many freezes were needed for missed days.
({int streak, int usedFreezes}) nextDayStreak({
  required int streak,
  required DateTime? last,
  required DateTime now,
  required int freezes,
}) {
  if (last == null) return (streak: 1, usedFreezes: 0);
  final gap = daysBetween(last, now);
  if (gap <= 0) return (streak: streak < 1 ? 1 : streak, usedFreezes: 0);
  final missed = gap - 1;
  if (missed <= freezes) return (streak: streak + 1, usedFreezes: missed);
  return (streak: 1, usedFreezes: 0);
}

/// What to show for a streak now: 0 once it can no longer be saved.
int shownStreak({required int streak, required DateTime? last, required DateTime now, required int freezes}) {
  if (last == null) return 0;
  return daysBetween(last, now) - 1 <= freezes ? streak : 0;
}

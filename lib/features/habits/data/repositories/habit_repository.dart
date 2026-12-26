import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../habit_math.dart';
import '../models/habit_model.dart';

class HabitRepository extends SyncedStore<HabitModel> {
  HabitRepository(super.isar, super.cloud);

  @override
  String get table => 'habits';

  @override
  IsarCollection<HabitModel> get rows => isar.habitModels;

  static HabitMath mathOf(HabitModel habit) =>
      HabitMath(habit.completionHistory ?? const [], timesPerWeek: habit.timesPerWeek ?? 7);

  /// The saved streak is from the day of the last tick; the shown one is from today.
  Stream<List<HabitModel>> watchHabits() => watch().map((list) {
    final now = DateTime.now();
    for (final habit in list) {
      habit.currentStreak = mathOf(habit).currentStreak(now);
    }
    return list;
  });

  /// Ticks or unticks [day] (today when left out). Returns the habit and if it is now done.
  Future<({HabitModel habit, bool done})?> toggleDay(int id, [DateTime? day]) => inOrder(() async {
    final habit = await find(id);
    if (habit == null) return null;
    final now = DateTime.now();
    final target = day ?? now;
    if (daysBetween(now, target) > 0) return (habit: habit, done: false);
    final history = [...?habit.completionHistory];
    final done = !mathOf(habit).isDoneOn(target);
    if (done) {
      history.add(target);
    } else {
      history.removeWhere((d) => daysBetween(d, target) == 0);
    }
    history.sort();
    habit.completionHistory = history;
    final math = mathOf(habit);
    final longest = math.longestStreak();
    habit
      ..lastCompleted = history.lastOrNull
      ..currentStreak = math.currentStreak(now)
      ..longestStreak = longest;
    await save(habit);
    return (habit: habit, done: done);
  });

  @override
  bool isSame(HabitModel local, HabitModel remote) => local.title == remote.title;

  @override
  Map<String, dynamic> toCloud(HabitModel r) => {
    'title': r.title,
    'description': r.description,
    'current_streak': r.currentStreak,
    'longest_streak': r.longestStreak,
    'last_completed': r.lastCompleted?.toUtc().toIso8601String(),
    'completion_history': [for (final d in r.completionHistory ?? const <DateTime>[]) d.toUtc().toIso8601String()],
    'times_per_week': r.timesPerWeek ?? 7,
    'reminder_minute': r.reminderMinute,
  };

  @override
  HabitModel fromCloud(Map<String, dynamic> d, HabitModel? r) => (r ?? HabitModel())
    ..title = d['title'] as String? ?? ''
    ..description = d['description'] as String?
    ..currentStreak = (d['current_streak'] as num?)?.toInt() ?? 0
    ..longestStreak = (d['longest_streak'] as num?)?.toInt() ?? 0
    ..lastCompleted = DateTime.tryParse('${d['last_completed']}')?.toLocal()
    ..completionHistory = [
      for (final value in d['completion_history'] as List? ?? const [])
        if (DateTime.tryParse('$value') case final time?) time.toLocal(),
    ]
    ..timesPerWeek = (d['times_per_week'] as num?)?.toInt() ?? 7
    ..reminderMinute = (d['reminder_minute'] as num?)?.toInt();
}

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../../core/sync/synced_store.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../../notifications/data/services/notification_service.dart';
import '../../data/models/habit_model.dart';
import '../../data/repositories/habit_repository.dart';

part 'habit_notifier.g.dart';

@Riverpod(keepAlive: true)
HabitRepository habitRepository(HabitRepositoryRef ref) =>
    HabitRepository(ref.watch(isarProvider), ref.watch(cloudStoreProvider));

@riverpod
class HabitListNotifier extends _$HabitListNotifier {
  HabitRepository get _habits => ref.read(habitRepositoryProvider);

  @override
  Stream<List<HabitModel>> build() => ref.watch(habitRepositoryProvider).watchHabits();

  static int _reminderId(int habitId) => 200000 + habitId;

  Future<void> addHabit(String title, {String? description, int timesPerWeek = 7, int? reminderMinute}) =>
      saveHabit(HabitModel()
        ..title = title
        ..description = description
        ..currentStreak = 0
        ..longestStreak = 0
        ..timesPerWeek = timesPerWeek
        ..reminderMinute = reminderMinute
        ..completionHistory = []);

  Future<void> saveHabit(HabitModel habit) async {
    await _habits.save(habit);
    await _setReminder(habit);
  }

  Future<void> _setReminder(HabitModel habit) async {
    final minute = habit.reminderMinute;
    if (minute == null) return NotificationService.cancelReminder(_reminderId(habit.id));
    await NotificationService.scheduleDailyReminder(
      id: _reminderId(habit.id),
      title: habit.title,
      body: habit.description ?? 'Time for your habit.',
      hour: minute ~/ 60,
      minute: minute % 60,
    );
  }

  /// Ticks or unticks a day. Only the first tick of today earns something.
  Future<({int streak, bool done, bool rewarded})?> toggleDay(int id, [DateTime? day]) async {
    final game = ref.read(gamificationProvider.notifier);
    final result = await _habits.toggleDay(id, day);
    if (result == null) return null;
    final (:habit, :done) = result;
    final today = day == null || daysBetween(day, DateTime.now()) == 0;
    var rewarded = false;
    if (done && today) {
      final streak = habit.currentStreak;
      final milestone = const {3, 7, 14, 30, 60, 100}.contains(streak);
      rewarded = await game.rewardOncePerDay(
        'habit/${habit.uid}',
        xp: 15 + (milestone ? streak * 5 : 0),
        coins: 5 + (milestone ? streak * 2 : 0),
      );
      await game.noteHabitDay();
    }
    return (streak: habit.currentStreak, done: done, rewarded: rewarded);
  }

  Future<void> deleteHabit(int id) async {
    await _habits.remove(id);
    await NotificationService.cancelReminder(_reminderId(id));
  }
}

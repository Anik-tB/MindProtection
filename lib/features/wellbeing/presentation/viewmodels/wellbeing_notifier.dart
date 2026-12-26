import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../data/models/wellbeing_model.dart';
import '../../data/repositories/wellbeing_repository.dart';

part 'wellbeing_notifier.g.dart';

@Riverpod(keepAlive: true)
WellbeingRepository wellbeingRepository(WellbeingRepositoryRef ref) =>
    WellbeingRepository(ref.watch(isarProvider), ref.watch(cloudStoreProvider));

@riverpod
Stream<WellbeingLogModel?> todayWellbeingLog(TodayWellbeingLogRef ref) =>
    ref.watch(wellbeingRepositoryProvider).watchTodayLog();

@riverpod
Stream<List<WellbeingLogModel>> wellbeingHistory(WellbeingHistoryRef ref) =>
    ref.watch(wellbeingRepositoryProvider).watch();

@riverpod
class WellbeingNotifier extends _$WellbeingNotifier {
  @override
  Future<WellbeingLogModel> build() => ref.watch(wellbeingRepositoryProvider).logFor(DateTime.now());

  Future<WellbeingLogModel> _update(void Function(WellbeingLogModel log) change) =>
      ref.read(wellbeingRepositoryProvider).update(change);

  /// [liters] may be negative, to take back a glass that was logged by mistake.
  Future<void> addWater(double liters) async {
    final game = ref.read(gamificationProvider.notifier);
    final goal = ref.read(appSettingsProvider).waterGoalLiters;
    final log = await _update((log) {
      final sum = (log.waterIntakeLiters + liters).clamp(0.0, 10.0);
      log.waterIntakeLiters = (sum * 100).round() / 100;
    });
    if (liters > 0) await game.rewardOncePerDay('water', xp: 5);
    if (log.waterIntakeLiters >= goal) await game.rewardOncePerDay('water-goal', xp: 15, coins: 5);
  }

  Future<void> updateSleep(double hours) async {
    final game = ref.read(gamificationProvider.notifier);
    await _update((log) => log.sleepDurationHours = hours.clamp(0.0, 24.0));
    if (hours >= 7 && hours <= 9) await game.rewardOncePerDay('sleep', xp: 15, coins: 5);
  }

  Future<void> logMood(int rating, {String? note}) async {
    final game = ref.read(gamificationProvider.notifier);
    await _update((log) {
      log
        ..moodRating = rating.clamp(1, 5)
        ..moodLogged = true;
      if (note != null) log.note = note.trim().isEmpty ? null : note.trim();
    });
    // A bad day earns as much as a good one: the point is to look.
    await game.rewardOncePerDay('mood', xp: 5);
  }

  Future<void> logMindfulness(int minutes) async {
    if (minutes <= 0) return;
    final game = ref.read(gamificationProvider.notifier);
    await _update((log) => log.mindfulMinutes += minutes);
    await game.reward(xp: minutes * 5, coins: minutes >= 2 ? minutes * 2 : 0);
  }
}

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../../core/sync/synced_store.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../data/models/routine_model.dart';
import '../../data/repositories/routine_repository.dart';

part 'routine_notifier.g.dart';

@Riverpod(keepAlive: true)
RoutineRepository routineRepository(RoutineRepositoryRef ref) =>
    RoutineRepository(ref.watch(isarProvider), ref.watch(cloudStoreProvider));

@riverpod
class RoutineList extends _$RoutineList {
  RoutineRepository get _routines => ref.read(routineRepositoryProvider);

  @override
  Stream<List<RoutineModel>> build() => ref.watch(routineRepositoryProvider).watchToday();

  Future<void> addRoutine(String title, String timeOfDay) => _routines.save(RoutineModel()
    ..title = title
    ..timeOfDay = timeOfDay
    ..isCompleted = false
    ..lastChecked = DateTime.now());

  Future<void> toggleRoutine(int id) async {
    final game = ref.read(gamificationProvider.notifier);
    final routine = await _routines.toggle(id);
    if (routine == null || !routine.isCompleted) return;
    final now = DateTime.now();
    if (routine.rewardedAt != null && daysBetween(routine.rewardedAt!, now) == 0) return;
    routine.rewardedAt = now;
    await _routines.save(routine);
    await game.reward(xp: 10, coins: 2);
  }

  Future<void> deleteRoutine(int id) => _routines.remove(id);
}

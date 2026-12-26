import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../data/models/goal_model.dart';
import '../../data/repositories/goal_repository.dart';

part 'goal_notifier.g.dart';

@Riverpod(keepAlive: true)
GoalRepository goalRepository(GoalRepositoryRef ref) =>
    GoalRepository(ref.watch(isarProvider), ref.watch(cloudStoreProvider));

@riverpod
class GoalList extends _$GoalList {
  GoalRepository get _goals => ref.read(goalRepositoryProvider);

  @override
  Stream<List<GoalModel>> build() => ref.watch(goalRepositoryProvider).watch();

  Future<void> addGoal(String title, bool isLongTerm, DateTime targetDate) => _goals.save(GoalModel()
    ..title = title
    ..isLongTerm = isLongTerm
    ..targetDate = targetDate
    ..progress = 0
    ..isCompleted = false);

  Future<void> toggleGoal(int id) async {
    final game = ref.read(gamificationProvider.notifier);
    await _rewardOnce(await _goals.toggle(id), game);
  }

  Future<void> setProgress(int id, int percent) async {
    final game = ref.read(gamificationProvider.notifier);
    await _rewardOnce(await _goals.setProgress(id, percent), game);
  }

  Future<void> _rewardOnce(GoalModel? goal, Gamification game) async {
    if (goal == null || !goal.isCompleted || goal.rewardedAt != null) return;
    goal.rewardedAt = DateTime.now();
    await _goals.save(goal);
    await game.reward(xp: goal.isLongTerm ? 100 : 30, coins: goal.isLongTerm ? 50 : 10);
  }

  Future<void> deleteGoal(int id) => _goals.remove(id);
}

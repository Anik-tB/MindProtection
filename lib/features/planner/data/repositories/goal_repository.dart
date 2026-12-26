import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../models/goal_model.dart';

class GoalRepository extends SyncedStore<GoalModel> {
  GoalRepository(super.isar, super.cloud);

  @override
  String get table => 'goals';

  @override
  IsarCollection<GoalModel> get rows => isar.goalModels;

  Future<GoalModel?> toggle(int id) => inOrder(() async {
    final goal = await find(id);
    if (goal == null) return null;
    goal.isCompleted = !goal.isCompleted;
    await save(goal);
    return goal;
  });

  /// Reaching 100 completes the goal, going below opens it again.
  Future<GoalModel?> setProgress(int id, int percent) => inOrder(() async {
    final goal = await find(id);
    if (goal == null) return null;
    goal
      ..progress = percent.clamp(0, 100)
      ..isCompleted = percent >= 100;
    await save(goal);
    return goal;
  });

  @override
  bool isSame(GoalModel local, GoalModel remote) =>
      local.title == remote.title && local.isLongTerm == remote.isLongTerm;

  @override
  Map<String, dynamic> toCloud(GoalModel r) => {
    'title': r.title,
    'is_long_term': r.isLongTerm,
    'target_date': r.targetDate.toUtc().toIso8601String(),
    'is_completed': r.isCompleted,
    'progress': r.progress ?? 0,
    'rewarded_at': r.rewardedAt?.toUtc().toIso8601String(),
  };

  @override
  GoalModel fromCloud(Map<String, dynamic> d, GoalModel? r) => (r ?? GoalModel())
    ..title = d['title'] as String? ?? ''
    ..isLongTerm = d['is_long_term'] == true
    ..targetDate = (DateTime.tryParse('${d['target_date']}') ?? DateTime.now()).toLocal()
    ..isCompleted = d['is_completed'] == true
    ..progress = (d['progress'] as num?)?.toInt() ?? 0
    ..rewardedAt = DateTime.tryParse('${d['rewarded_at']}')?.toLocal();
}

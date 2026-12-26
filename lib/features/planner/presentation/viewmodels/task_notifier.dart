import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';

part 'task_notifier.g.dart';

@Riverpod(keepAlive: true)
TaskRepository taskRepository(TaskRepositoryRef ref) =>
    TaskRepository(ref.watch(isarProvider), ref.watch(cloudStoreProvider));

@riverpod
class TaskList extends _$TaskList {
  TaskRepository get _tasks => ref.read(taskRepositoryProvider);

  @override
  Stream<List<TaskModel>> build() => ref.watch(taskRepositoryProvider).watchSorted();

  Future<void> addTask(
    String title, {
    String? description,
    required DateTime scheduleTime,
    required String priority,
    String? repeat,
  }) =>
      _tasks.save(TaskModel()
        ..title = title
        ..description = description
        ..scheduleTime = scheduleTime
        ..priority = priority
        ..repeat = repeat
        ..isCompleted = false);

  /// Returns true when this earned the reward. A task earns it once.
  Future<bool> toggleTask(int id) async {
    final game = ref.read(gamificationProvider.notifier);
    final task = await _tasks.toggle(id);
    if (task == null || !task.isCompleted || task.rewardedAt != null) return false;
    task.rewardedAt = DateTime.now();
    await _tasks.save(task);
    await game.reward(xp: 20, coins: 5);
    return true;
  }

  Future<void> updateTask(TaskModel task) => _tasks.save(task);

  Future<void> deleteTask(int id) => _tasks.remove(id);
}

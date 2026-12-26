import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../models/task_model.dart';

class TaskRepository extends SyncedStore<TaskModel> {
  TaskRepository(super.isar, super.cloud);

  @override
  String get table => 'tasks';

  @override
  IsarCollection<TaskModel> get rows => isar.taskModels;

  /// Open tasks first, then by time.
  Stream<List<TaskModel>> watchSorted() => watch().map(
    (list) => list
      ..sort(
        (a, b) => a.isCompleted != b.isCompleted ? (a.isCompleted ? 1 : -1) : a.scheduleTime.compareTo(b.scheduleTime),
      ),
  );

  /// Marks the task as done or open. Returns the task, or null when it is gone.
  /// A repeated task leaves the finished one in the list and adds the next one.
  Future<TaskModel?> toggle(int id) => inOrder(() async {
    final task = await find(id);
    if (task == null) return null;
    task.isCompleted = !task.isCompleted;
    final next = task.isCompleted ? nextOccurrence(task, DateTime.now()) : null;
    if (next != null) {
      await save(
        TaskModel()
          ..title = task.title
          ..description = task.description
          ..priority = task.priority
          ..repeat = task.repeat
          ..scheduleTime = next
          ..isCompleted = false,
      );
      // The new one carries the repetition on; doing this one twice must not add two.
      task.repeat = null;
    }
    await save(task);
    return task;
  });

  /// The next time after [now], at the same hour as before.
  static DateTime? nextOccurrence(TaskModel task, DateTime now) {
    final step = switch (task.repeat) {
      'daily' => 1,
      'weekly' => 7,
      _ => 0,
    };
    if (step == 0) return null;
    final from = task.scheduleTime;
    var days = step;
    DateTime at() => DateTime(from.year, from.month, from.day + days, from.hour, from.minute);
    while (!at().isAfter(now)) {
      days += step;
    }
    return at();
  }

  @override
  bool isSame(TaskModel local, TaskModel remote) =>
      local.title == remote.title && local.scheduleTime.isAtSameMomentAs(remote.scheduleTime);

  @override
  Map<String, dynamic> toCloud(TaskModel r) => {
    'title': r.title,
    'description': r.description,
    'schedule_time': r.scheduleTime.toUtc().toIso8601String(),
    'priority': r.priority,
    'is_completed': r.isCompleted,
    'repeat': r.repeat,
    'rewarded_at': r.rewardedAt?.toUtc().toIso8601String(),
  };

  @override
  TaskModel fromCloud(Map<String, dynamic> d, TaskModel? r) => (r ?? TaskModel())
    ..title = d['title'] as String? ?? ''
    ..description = d['description'] as String?
    ..scheduleTime = DateTime.parse(d['schedule_time'] as String).toLocal()
    ..priority = d['priority'] as String? ?? 'Medium'
    ..isCompleted = d['is_completed'] == true
    ..repeat = d['repeat'] as String?
    ..rewardedAt = DateTime.tryParse('${d['rewarded_at']}')?.toLocal();
}

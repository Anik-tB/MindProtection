import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'task_model.g.dart';

@collection
class TaskModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late String title;
  
  String? description;
  
  late DateTime scheduleTime;
  
  late String priority; // 'High', 'Medium', 'Low'
  
  late bool isCompleted;

  /// 'none', 'daily' or 'weekly'. A repeated task comes back when it is done.
  String? repeat;

  /// When the reward for this task was given, so that it is given once.
  DateTime? rewardedAt;

  @override
  @Index()
  String? uid;

  @override
  DateTime? updatedAt;

  @override
  bool isDeleted = false;

  @override
  bool needsSync = true;
}

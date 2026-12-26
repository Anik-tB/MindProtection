import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'goal_model.g.dart';

@collection
class GoalModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late String title;

  late bool isLongTerm;

  late DateTime targetDate;

  late bool isCompleted;

  /// 0 to 100.
  int? progress;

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

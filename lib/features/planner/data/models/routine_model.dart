import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'routine_model.g.dart';

@collection
class RoutineModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late String title;

  late String timeOfDay; // 'Morning', 'Study', 'Night'

  late bool isCompleted;

  late DateTime lastChecked;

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

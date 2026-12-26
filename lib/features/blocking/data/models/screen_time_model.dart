import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'screen_time_model.g.dart';

@collection
class ScreenTimeModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late String packageName;
  
  late String appName;
  
  late int usageMinutes;
  
  late DateTime date;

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

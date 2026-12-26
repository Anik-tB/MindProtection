import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'focus_session_model.g.dart';

@collection
class FocusSessionModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late String subject;
  
  @Index()
  late DateTime startTime;
  
  late int durationMinutes;
  
  late bool isDeepFocus;
  
  late bool isCompleted;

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

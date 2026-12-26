import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'recovery_event_model.g.dart';

/// One urge or one relapse, written down by the person.
@collection
class RecoveryEventModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime time;

  /// True for a relapse, false for an urge that was noticed.
  late bool isRelapse;

  late String trigger;

  /// 1 to 10, or null when it was not given.
  int? intensity;

  String? feeling;
  String? note;
  String? plan;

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

import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'sobriety_model.g.dart';

@collection
class SobrietyModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late DateTime sobrietyStartDate;

  late int currentStreakDays;

  late int longestStreakDays;

  List<DateTime>? relapseDates;

  List<String>? triggersLog;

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

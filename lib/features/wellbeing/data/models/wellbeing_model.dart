import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'wellbeing_model.g.dart';

@collection
class WellbeingLogModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late double waterIntakeLiters;

  late double sleepDurationHours;

  late int moodRating; // 1 to 5 scale

  late int mindfulMinutes = 0;

  @Index()
  late DateTime date;

  /// False until a mood was chosen; [moodRating] is 3 before that.
  bool? moodLogged;
  String? note;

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

import 'package:isar/isar.dart';

import '../../../../core/sync/synced_record.dart';

part 'habit_model.g.dart';

@collection
class HabitModel implements SyncedRecord {
  @override
  Id id = Isar.autoIncrement;

  late String title;
  
  String? description;
  
  late int currentStreak;
  
  late int longestStreak;
  
  DateTime? lastCompleted;
  
  List<DateTime>? completionHistory;

  /// How many days of the week the habit is planned for, 1 to 7.
  int? timesPerWeek;

  /// A daily reminder as minutes after midnight, or null.
  int? reminderMinute;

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

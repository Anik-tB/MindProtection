import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../models/wellbeing_model.dart';

class WellbeingRepository extends SyncedStore<WellbeingLogModel> {
  WellbeingRepository(super.isar, super.cloud);

  @override
  String get table => 'wellbeing_logs';

  @override
  IsarCollection<WellbeingLogModel> get rows => isar.wellbeingLogModels;

  /// There is one log for each day, on whichever phone it was written.
  @override
  String? fixedUid(WellbeingLogModel record) => namedUid('wellbeing/${dayKey(record.date)}');

  static WellbeingLogModel empty(DateTime day) => WellbeingLogModel()
    ..waterIntakeLiters = 0
    ..sleepDurationHours = 0
    ..moodRating = 3
    ..moodLogged = false
    ..mindfulMinutes = 0
    ..date = dayOf(day);

  /// The day is looked up for every change, so the log changes at midnight.
  Stream<WellbeingLogModel?> watchTodayLog() =>
      watch().map((list) => list.where((l) => daysBetween(l.date, DateTime.now()) == 0).firstOrNull);

  Future<WellbeingLogModel> logFor(DateTime day) async =>
      (await all()).where((l) => daysBetween(l.date, day) == 0).firstOrNull ?? empty(day);

  Future<WellbeingLogModel> update(void Function(WellbeingLogModel log) change, {DateTime? day}) => inOrder(() async {
    final log = await logFor(day ?? DateTime.now());
    change(log);
    await save(log);
    return log;
  });

  @override
  Map<String, dynamic> toCloud(WellbeingLogModel r) => {
    'water_intake_liters': r.waterIntakeLiters,
    'sleep_duration_hours': r.sleepDurationHours,
    'mood_rating': r.moodRating,
    'mood_logged': r.moodLogged ?? r.moodRating != 3,
    'mindful_minutes': r.mindfulMinutes,
    'note': r.note,
    'date': '${dayKey(r.date)}T00:00:00Z',
  };

  @override
  WellbeingLogModel fromCloud(Map<String, dynamic> d, WellbeingLogModel? r) {
    // The date is a calendar day: moving it into the zone of the phone could shift it.
    final parts = '${d['date']}'.split('T').first.split(' ').first.split('-').map(int.parse).toList();
    return (r ?? WellbeingLogModel())
      ..waterIntakeLiters = (d['water_intake_liters'] as num?)?.toDouble() ?? 0
      ..sleepDurationHours = (d['sleep_duration_hours'] as num?)?.toDouble() ?? 0
      ..moodRating = ((d['mood_rating'] as num?)?.toInt() ?? 3).clamp(1, 5)
      ..moodLogged = d['mood_logged'] as bool? ?? d['mood_rating'] != 3
      ..mindfulMinutes = (d['mindful_minutes'] as num?)?.toInt() ?? 0
      ..note = d['note'] as String?
      ..date = DateTime(parts[0], parts[1], parts[2]);
  }
}

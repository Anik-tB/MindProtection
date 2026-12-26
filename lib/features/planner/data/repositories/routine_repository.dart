import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../models/routine_model.dart';

class RoutineRepository extends SyncedStore<RoutineModel> {
  RoutineRepository(super.isar, super.cloud);

  @override
  String get table => 'routines';

  @override
  IsarCollection<RoutineModel> get rows => isar.routineModels;

  /// A routine is done for one day only. A tick from yesterday counts as open.
  static bool isDoneOn(RoutineModel routine, DateTime day) =>
      routine.isCompleted && daysBetween(routine.lastChecked, day) == 0;

  Stream<List<RoutineModel>> watchToday() => watch().map((list) {
    final now = DateTime.now();
    for (final routine in list) {
      routine.isCompleted = isDoneOn(routine, now);
    }
    return list;
  });

  Future<RoutineModel?> toggle(int id) => inOrder(() async {
    final routine = await find(id);
    if (routine == null) return null;
    final now = DateTime.now();
    routine
      ..isCompleted = !isDoneOn(routine, now)
      ..lastChecked = now;
    await save(routine);
    return routine;
  });

  @override
  bool isSame(RoutineModel local, RoutineModel remote) =>
      local.title == remote.title && local.timeOfDay == remote.timeOfDay;

  @override
  Map<String, dynamic> toCloud(RoutineModel r) => {
    'title': r.title,
    'time_of_day': r.timeOfDay,
    'is_completed': r.isCompleted,
    'last_checked': r.lastChecked.toUtc().toIso8601String(),
    'rewarded_at': r.rewardedAt?.toUtc().toIso8601String(),
  };

  @override
  RoutineModel fromCloud(Map<String, dynamic> d, RoutineModel? r) => (r ?? RoutineModel())
    ..title = d['title'] as String? ?? ''
    ..timeOfDay = d['time_of_day'] as String? ?? 'Morning'
    ..isCompleted = d['is_completed'] == true
    ..lastChecked = (DateTime.tryParse('${d['last_checked']}') ?? DateTime.now()).toLocal()
    ..rewardedAt = DateTime.tryParse('${d['rewarded_at']}')?.toLocal();
}

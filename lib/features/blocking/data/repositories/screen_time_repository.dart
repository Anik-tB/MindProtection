import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../models/screen_time_entry.dart';
import '../models/screen_time_model.dart';
import '../services/android_blocking_service.dart';

class ScreenTimeRepository extends SyncedStore<ScreenTimeModel> {
  ScreenTimeRepository(super.isar, super.cloud);

  @override
  String get table => 'screen_times';

  @override
  IsarCollection<ScreenTimeModel> get rows => isar.screenTimeModels;

  @override
  String? fixedUid(ScreenTimeModel r) => namedUid('screen/${dayKey(r.date)}/${r.packageName}');

  /// Asks Android for the usage of today and keeps it, so that a history grows.
  Future<List<ScreenTimeEntry>> getDailyUsage() async {
    final live = (await AndroidBlockingService.getUsageStats()).map(ScreenTimeEntry.fromMap).toList();
    if (live.isNotEmpty) {
      await saveDailyUsage(live);
      return live;
    }
    return [
      for (final m in await getHistoricalUsage(0))
        ScreenTimeEntry(packageName: m.packageName, appName: m.appName, usageMinutes: m.usageMinutes),
    ];
  }

  /// The last [daysBack] days and today, newest and longest first.
  Future<List<ScreenTimeModel>> getHistoricalUsage(int daysBack) async {
    final now = DateTime.now();
    return (await all()).where((m) => daysBetween(m.date, now) <= daysBack).toList()..sort((a, b) {
      final byDay = b.date.compareTo(a.date);
      return byDay != 0 ? byDay : b.usageMinutes.compareTo(a.usageMinutes);
    });
  }

  Future<void> saveDailyUsage(List<ScreenTimeEntry> entries) => inOrder(() async {
    final today = dayOf(DateTime.now());
    final known = {for (final m in await getHistoricalUsage(0)) m.packageName: m};
    final changed = <ScreenTimeModel>[];
    for (final entry in entries) {
      if (entry.usageMinutes <= 0 || entry.packageName.isEmpty) continue;
      final model = known[entry.packageName] ?? (ScreenTimeModel()..packageName = entry.packageName);
      if (model.uid != null && model.usageMinutes == entry.usageMinutes) continue;
      model
        ..appName = entry.appName
        ..usageMinutes = entry.usageMinutes
        ..date = today
        ..uid = namedUid('screen/${dayKey(today)}/${entry.packageName}')
        ..updatedAt = DateTime.now().toUtc()
        ..needsSync = true;
      changed.add(model);
    }
    if (changed.isEmpty) return;
    // Goes to the cloud with the next full sync, not for each minute of use.
    await isar.writeTxn(() => rows.putAll(changed));
  });

  @override
  Map<String, dynamic> toCloud(ScreenTimeModel r) => {
    'package_name': r.packageName,
    'app_name': r.appName,
    'usage_minutes': r.usageMinutes,
    'date': dayKey(r.date),
  };

  @override
  ScreenTimeModel fromCloud(Map<String, dynamic> d, ScreenTimeModel? r) => (r ?? ScreenTimeModel())
    ..packageName = d['package_name'] as String? ?? ''
    ..appName = d['app_name'] as String? ?? d['package_name'] as String? ?? ''
    ..usageMinutes = (d['usage_minutes'] as num?)?.toInt() ?? 0
    ..date = dayOf(DateTime.tryParse('${d['date']}') ?? DateTime.now());
}

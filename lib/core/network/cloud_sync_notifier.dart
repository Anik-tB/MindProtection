import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/blocking/data/repositories/screen_time_repository.dart';
import '../../features/focus/presentation/viewmodels/focus_timer_notifier.dart';
import '../../features/habits/presentation/viewmodels/habit_notifier.dart';
import '../../features/planner/presentation/viewmodels/goal_notifier.dart';
import '../../features/planner/presentation/viewmodels/routine_notifier.dart';
import '../../features/planner/presentation/viewmodels/task_notifier.dart';
import '../../features/recovery/presentation/viewmodels/recovery_notifier.dart';
import '../../features/wellbeing/presentation/viewmodels/wellbeing_notifier.dart';
import '../data_providers.dart';
import '../settings/app_settings.dart';
import '../sync/synced_store.dart';

part 'cloud_sync_notifier.g.dart';

@Riverpod(keepAlive: true)
ScreenTimeRepository screenTimeRepository(ScreenTimeRepositoryRef ref) =>
    ScreenTimeRepository(ref.watch(isarProvider), ref.watch(cloudStoreProvider));

class CloudSyncState {
  const CloudSyncState({this.isSyncing = false, this.lastSyncedAt, this.failed = const [], this.reason});

  final bool isSyncing;
  final DateTime? lastSyncedAt;

  /// The parts that could not be synced the last time.
  final List<String> failed;
  final String? reason;
}

@Riverpod(keepAlive: true)
class CloudSyncNotifier extends _$CloudSyncNotifier {
  static const _lastKey = 'last_synced_at';

  @override
  CloudSyncState build() {
    final last = ref.watch(sharedPreferencesProvider).getInt(_lastKey);
    return CloudSyncState(lastSyncedAt: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last));
  }

  /// Every kind of row, with a name to show.
  List<(String, SyncedStore)> get stores {
    final recovery = ref.read(recoveryRepositoryProvider);
    return [
      ('Tasks', ref.read(taskRepositoryProvider)),
      ('Routines', ref.read(routineRepositoryProvider)),
      ('Goals', ref.read(goalRepositoryProvider)),
      ('Habits', ref.read(habitRepositoryProvider)),
      ('Focus sessions', ref.read(focusRepositoryProvider)),
      ('Wellbeing', ref.read(wellbeingRepositoryProvider)),
      ('Screen time', ref.read(screenTimeRepositoryProvider)),
      ('Recovery', recovery),
      ('Recovery journal', recovery.events),
    ];
  }

  /// True when everything is in the cloud. One part that fails does not stop
  /// the others, and the state tells which one it was.
  Future<bool> syncAllRepositories() async {
    if (state.isSyncing) return false;
    if (ref.read(cloudStoreProvider).userId == null) return false;
    state = CloudSyncState(isSyncing: true, lastSyncedAt: state.lastSyncedAt);
    final failed = <String>[];
    String? reason;
    for (final (name, store) in stores) {
      try {
        await store.sync();
      } catch (e) {
        debugPrint('Sync of $name failed: $e');
        failed.add(name);
        reason ??= '$e';
      }
    }
    var last = state.lastSyncedAt;
    if (failed.isEmpty) {
      last = DateTime.now();
      await ref.read(sharedPreferencesProvider).setInt(_lastKey, last.millisecondsSinceEpoch);
    }
    state = CloudSyncState(lastSyncedAt: last, failed: failed, reason: reason);
    return failed.isEmpty;
  }

  Future<int> waitingRows() async {
    var count = 0;
    for (final (_, store) in stores) {
      if (store.cloud.userId == null) continue;
      count += await store.waiting();
    }
    return count;
  }
}

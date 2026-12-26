import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/sync/cloud_store.dart';
import '../../../blocking/data/services/android_blocking_service.dart';
import '../../../blocking/presentation/viewmodels/app_blocker_notifier.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../data/models/recovery_event_model.dart';
import '../../data/models/sobriety_model.dart';
import '../../data/repositories/recovery_repository.dart';

part 'recovery_notifier.g.dart';

/// The journal is only sent to the cloud after a clear yes.
@Riverpod(keepAlive: true)
CloudStore recoveryCloudStore(RecoveryCloudStoreRef ref) =>
    ref.watch(appSettingsProvider.select((s) => s.syncRecovery))
        ? ref.watch(cloudStoreProvider)
        : const NoCloudStore();

@Riverpod(keepAlive: true)
RecoveryRepository recoveryRepository(RecoveryRepositoryRef ref) {
  final cloud = ref.watch(recoveryCloudStoreProvider);
  final isar = ref.watch(isarProvider);
  return RecoveryRepository(isar, cloud, RecoveryEventRepository(isar, cloud));
}

@riverpod
Stream<List<RecoveryEventModel>> recoveryEvents(RecoveryEventsRef ref) =>
    ref.watch(recoveryRepositoryProvider).events.watchNewestFirst();

@Riverpod(keepAlive: true)
class RecoveryNotifier extends _$RecoveryNotifier {
  RecoveryRepository get _recovery => ref.read(recoveryRepositoryProvider);

  @override
  Stream<SobrietyModel?> build() async* {
    final repository = ref.watch(recoveryRepositoryProvider);
    yield await repository.getOrCreate();
    yield* repository.watchSobriety();
  }

  RecoveryEventModel _event(String trigger, {int? intensity, String? feeling, String? note, String? plan}) {
    String? clean(String? text) => text == null || text.trim().isEmpty ? null : text.trim();
    return RecoveryEventModel()
      ..time = ref.read(clockProvider)()
      ..isRelapse = false
      ..trigger = trigger.trim()
      ..intensity = intensity
      ..feeling = clean(feeling)
      ..note = clean(note)
      ..plan = clean(plan);
  }

  Future<void> reportRelapse(String trigger, {int? intensity, String? feeling, String? note, String? plan}) =>
      _recovery.logRelapse(_event(trigger, intensity: intensity, feeling: feeling, note: note, plan: plan));

  /// Returns true when it earned something. Only the first three of a day do.
  Future<bool> reportUrge(String trigger, {int? intensity, String? feeling, String? note}) async {
    final game = ref.read(gamificationProvider.notifier);
    await _recovery.logUrge(_event(trigger, intensity: intensity, feeling: feeling, note: note));
    for (var i = 1; i <= 3; i++) {
      if (await game.rewardOncePerDay('urge$i', xp: 20, coins: 5)) return true;
    }
    return false;
  }

  Future<void> setStart(DateTime start) => _recovery.setStart(start);
  Future<void> deleteEvent(int id) => _recovery.events.remove(id);
}

/// How long the emergency shield closes every app but the phone.
const kShieldDuration = Duration(minutes: 15);

/// The moment at which the shield ends, or null.
final shieldUntilProvider = Provider<DateTime?>((ref) {
  final until = ref.watch(blockPolicyProvider.select((p) => p.emergencyUntil));
  return until == 0 ? null : DateTime.fromMillisecondsSinceEpoch(until);
});

/// Starts the shield. It ends by itself, also when the app is closed.
Future<void> startShield(BlockPolicyNotifier policy, {bool screenOff = false}) async {
  final until = DateTime.now().add(kShieldDuration);
  await policy.change((p) => p.copyWith(emergencyUntil: until.millisecondsSinceEpoch));
  if (screenOff) await AndroidBlockingService.lockScreen();
}

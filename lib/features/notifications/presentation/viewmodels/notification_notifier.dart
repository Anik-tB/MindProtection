import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/settings/app_settings.dart';
import '../../data/services/notification_service.dart';

part 'notification_notifier.g.dart';

class NotificationState {
  final bool isPermissionGranted;
  final bool isMorningFocusEnabled;
  final int morningHour;
  final int morningMinute;
  final bool isEveningReflectionEnabled;
  final int eveningHour;
  final int eveningMinute;
  final bool isHydrationNudgeEnabled;
  final bool isStreakWarningEnabled;
  final List<VaultNotificationItem> vaultItems;

  const NotificationState({
    required this.isPermissionGranted,
    required this.isMorningFocusEnabled,
    required this.morningHour,
    required this.morningMinute,
    required this.isEveningReflectionEnabled,
    required this.eveningHour,
    required this.eveningMinute,
    required this.isHydrationNudgeEnabled,
    required this.isStreakWarningEnabled,
    required this.vaultItems,
  });

  NotificationState copyWith({
    bool? isPermissionGranted,
    bool? isMorningFocusEnabled,
    int? morningHour,
    int? morningMinute,
    bool? isEveningReflectionEnabled,
    int? eveningHour,
    int? eveningMinute,
    bool? isHydrationNudgeEnabled,
    bool? isStreakWarningEnabled,
    List<VaultNotificationItem>? vaultItems,
  }) {
    return NotificationState(
      isPermissionGranted: isPermissionGranted ?? this.isPermissionGranted,
      isMorningFocusEnabled: isMorningFocusEnabled ?? this.isMorningFocusEnabled,
      morningHour: morningHour ?? this.morningHour,
      morningMinute: morningMinute ?? this.morningMinute,
      isEveningReflectionEnabled: isEveningReflectionEnabled ?? this.isEveningReflectionEnabled,
      eveningHour: eveningHour ?? this.eveningHour,
      eveningMinute: eveningMinute ?? this.eveningMinute,
      isHydrationNudgeEnabled: isHydrationNudgeEnabled ?? this.isHydrationNudgeEnabled,
      isStreakWarningEnabled: isStreakWarningEnabled ?? this.isStreakWarningEnabled,
      vaultItems: vaultItems ?? this.vaultItems,
    );
  }
}

/// The reminders of the app. The hours for water are spread over the day.
const _hydrationHours = [10, 12, 14, 16, 18, 20];
const _morningId = 1001, _eveningId = 1002, _streakId = 1003, _hydrationId = 1010;

@riverpod
class NotificationNotifier extends _$NotificationNotifier {
  @override
  FutureOr<NotificationState> build() async {
    final prefs = ref.watch(sharedPreferencesProvider);
    final granted = await NotificationService.checkPermission();
    final vault = await NotificationService.getVaultNotifications();
    final state = NotificationState(
      isPermissionGranted: granted,
      isMorningFocusEnabled: prefs.getBool('notif_morning_enabled') ?? true,
      morningHour: prefs.getInt('notif_morning_hour') ?? 8,
      morningMinute: prefs.getInt('notif_morning_min') ?? 0,
      isEveningReflectionEnabled: prefs.getBool('notif_evening_enabled') ?? true,
      eveningHour: prefs.getInt('notif_evening_hour') ?? 21,
      eveningMinute: prefs.getInt('notif_evening_min') ?? 0,
      isHydrationNudgeEnabled: prefs.getBool('notif_hydration_enabled') ?? false,
      isStreakWarningEnabled: prefs.getBool('notif_streak_enabled') ?? true,
      vaultItems: vault,
    );
    if (granted) await _schedule(state);
    return state;
  }

  /// Sets or removes every alarm, so that the phone does what the switches show.
  Future<void> _schedule(NotificationState s) async {
    await _daily(s.isMorningFocusEnabled, _morningId, 'Good morning',
        'Which one thing should get your best hour today?', s.morningHour, s.morningMinute);
    await _daily(s.isEveningReflectionEnabled, _eveningId, 'How was your day?',
        'Take two minutes to log sleep, water and mood.', s.eveningHour, s.eveningMinute);
    await _daily(s.isStreakWarningEnabled, _streakId, 'Keep your streak',
        'There is still time for one habit or a short focus session today.', 20, 30);
    for (final (index, hour) in _hydrationHours.indexed) {
      await _daily(s.isHydrationNudgeEnabled, _hydrationId + index, 'Time for a glass of water',
          'Log it in the app when you are done.', hour, 0);
    }
  }

  Future<void> _daily(bool on, int id, String title, String body, int hour, int minute) => on
      ? NotificationService.scheduleDailyReminder(id: id, title: title, body: body, hour: hour, minute: minute)
      : NotificationService.cancelReminder(id);

  Future<void> _apply(NotificationState next, Map<String, Object> saved) async {
    final prefs = ref.read(sharedPreferencesProvider);
    for (final MapEntry(:key, :value) in saved.entries) {
      value is bool ? await prefs.setBool(key, value) : await prefs.setInt(key, value as int);
    }
    state = AsyncValue.data(next);
    if (next.isPermissionGranted) await _schedule(next);
  }

  Future<void> checkPermission() async {
    final granted = await NotificationService.checkPermission();
    final now = state.value;
    if (now != null && now.isPermissionGranted != granted) {
      await _apply(now.copyWith(isPermissionGranted: granted), const {});
    }
  }

  Future<void> requestPermission() async {
    final granted = await NotificationService.requestPermission();
    final now = state.value;
    if (now != null) await _apply(now.copyWith(isPermissionGranted: granted), const {});
  }

  Future<void> toggleMorningFocus(bool value) async =>
      _apply(state.requireValue.copyWith(isMorningFocusEnabled: value), {'notif_morning_enabled': value});

  Future<void> setMorningTime(int hour, int minute) async => _apply(
        state.requireValue.copyWith(morningHour: hour, morningMinute: minute),
        {'notif_morning_hour': hour, 'notif_morning_min': minute},
      );

  Future<void> toggleEveningReflection(bool value) async =>
      _apply(state.requireValue.copyWith(isEveningReflectionEnabled: value), {'notif_evening_enabled': value});

  Future<void> setEveningTime(int hour, int minute) async => _apply(
        state.requireValue.copyWith(eveningHour: hour, eveningMinute: minute),
        {'notif_evening_hour': hour, 'notif_evening_min': minute},
      );

  Future<void> toggleHydrationNudge(bool value) async =>
      _apply(state.requireValue.copyWith(isHydrationNudgeEnabled: value), {'notif_hydration_enabled': value});

  Future<void> toggleStreakWarning(bool value) async =>
      _apply(state.requireValue.copyWith(isStreakWarningEnabled: value), {'notif_streak_enabled': value});

  Future<bool> testInstantNotification() => NotificationService.showInstantNotification(
        id: 9999,
        title: 'Reminders work',
        body: 'This is how MindProtection will remind you.',
      );

  Future<void> refreshVault() async {
    final items = await NotificationService.getVaultNotifications();
    final now = state.value;
    if (now != null) state = AsyncValue.data(now.copyWith(vaultItems: items));
  }

  Future<void> clearVault() async {
    await NotificationService.clearVaultNotifications();
    final now = state.value;
    if (now != null) state = AsyncValue.data(now.copyWith(vaultItems: []));
  }
}

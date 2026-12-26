import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Choices of the person that are kept on this phone.
class AppSettings {
  const AppSettings({
    this.name = 'Guardian',
    this.avatar = '🛡️',
    this.haptics = true,

    this.shareOnLeaderboard = false,
    this.syncRecovery = false,
    this.shareStatsWithAi = false,
    this.privateScreen = false,
    this.partnerName = '',
    this.partnerNumber = '',
    this.focusGoalMinutes = 60,
    this.waterGoalLiters = 2.0,
    this.guestMode = false,
  });

  final String name;
  final String avatar;
  final bool haptics;

  /// Name, level and focus minutes are seen by others only after a clear yes.
  final bool shareOnLeaderboard;

  /// The recovery journal stays on this phone unless this is on.
  final bool syncRecovery;
  final bool shareStatsWithAi;

  /// Hides the app in the list of open apps and stops screenshots.
  final bool privateScreen;
  final String partnerName;
  final String partnerNumber;
  final int focusGoalMinutes;
  final double waterGoalLiters;
  final bool guestMode;

  Map<String, Object> toMap() => {
        'user_profile_name': name,
        'user_profile_avatar': avatar,
        'app_haptics_enabled': haptics,
        'share_on_leaderboard': shareOnLeaderboard,
        'sync_recovery': syncRecovery,
        'share_stats_with_ai': shareStatsWithAi,
        'private_screen': privateScreen,
        'partner_name': partnerName,
        'partner_number': partnerNumber,
        'focus_goal_minutes': focusGoalMinutes,
        'water_goal_liters': waterGoalLiters,
        'guest_mode': guestMode,
      };

  factory AppSettings.fromMap(Object? Function(String key) read) {
    const d = AppSettings();
    T pick<T>(String key, T other) {
      final value = read(key);
      if (value is T) return value;
      if (other is double && value is num) return value.toDouble() as T;
      return other;
    }

    return AppSettings(
      name: pick('user_profile_name', d.name),
      avatar: pick('user_profile_avatar', d.avatar),
      haptics: pick('app_haptics_enabled', d.haptics),
      shareOnLeaderboard: pick('share_on_leaderboard', d.shareOnLeaderboard),
      syncRecovery: pick('sync_recovery', d.syncRecovery),
      shareStatsWithAi: pick('share_stats_with_ai', d.shareStatsWithAi),
      privateScreen: pick('private_screen', d.privateScreen),
      partnerName: pick('partner_name', d.partnerName),
      partnerNumber: pick('partner_number', d.partnerNumber),
      focusGoalMinutes: pick('focus_goal_minutes', d.focusGoalMinutes).clamp(10, 600),
      waterGoalLiters: pick('water_goal_liters', d.waterGoalLiters).clamp(0.5, 6.0),
      guestMode: pick('guest_mode', d.guestMode),
    );
  }

  AppSettings withValue(String key, Object value) {
    final map = {...toMap(), key: value};
    return AppSettings.fromMap((k) => map[k]);
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier(this._prefs) : super(AppSettings.fromMap(_prefs.get)) {
    AppHaptics.enabled = state.haptics;
  }

  final SharedPreferences _prefs;

  Future<void> set(String key, Object value) async {
    state = state.withValue(key, value);
    AppHaptics.enabled = state.haptics;
    await _write(key, state.toMap()[key]!);
  }

  Future<void> restore(Map<String, dynamic> values) async {
    state = AppSettings.fromMap((key) => values[key] ?? _prefs.get(key));
    AppHaptics.enabled = state.haptics;
    for (final entry in state.toMap().entries) {
      await _write(entry.key, entry.value);
    }
  }

  Future<void> _write(String key, Object value) async {
    switch (value) {
      case bool v:
        await _prefs.setBool(key, v);
      case int v:
        await _prefs.setInt(key, v);
      case double v:
        await _prefs.setDouble(key, v);
      default:
        await _prefs.setString(key, '$value');
    }
  }
}

/// Read before the first page is drawn, so that no setting (above all the PIN
/// lock) is unknown for a moment. Set in main() and in tests.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider has to be set at the start'),
);

final appSettingsProvider = StateNotifierProvider<AppSettingsNotifier, AppSettings>(
  (ref) => AppSettingsNotifier(ref.watch(sharedPreferencesProvider)),
);

/// Vibration that respects the switch in the settings.
class AppHaptics {
  static bool enabled = true;

  static Future<void> lightImpact() async => enabled ? HapticFeedback.lightImpact() : null;
  static Future<void> mediumImpact() async => enabled ? HapticFeedback.mediumImpact() : null;
  static Future<void> heavyImpact() async => enabled ? HapticFeedback.heavyImpact() : null;
  static Future<void> selectionClick() async => enabled ? HapticFeedback.selectionClick() : null;
  static Future<void> vibrate() async => enabled ? HapticFeedback.vibrate() : null;
}

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/blocking/data/models/block_policy.dart';
import '../../features/blocking/presentation/viewmodels/app_blocker_notifier.dart';
import '../../features/focus/data/models/focus_session_model.dart';
import '../../features/focus/presentation/viewmodels/focus_timer_notifier.dart';
import '../../features/gamification/data/models/gamification_model.dart';
import '../data_providers.dart';
import '../network/cloud_sync_notifier.dart';
import '../settings/app_settings.dart';

/// Thrown when a file is not a backup of this app.
class BackupException implements Exception {
  const BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Writes everything into one text and reads it back.
class DataExportService {
  DataExportService(this._ref);

  final Ref _ref;
  static const _format = 'mindprotection-backup';
  static const _version = 2;

  Future<String> exportJson() async {
    final tables = <String, Object>{};
    for (final (_, store) in _ref.read(cloudSyncNotifierProvider.notifier).stores) {
      tables[store.table] = await store.exportRows();
    }
    final game = await _ref.read(isarProvider).gamificationModels.get(1);
    return const JsonEncoder.withIndent('  ').convert({
      'format': _format,
      'version': _version,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
      if (game != null) 'gamification': _gameToJson(game),
      'settings': _ref.read(appSettingsProvider).toMap()..remove('guest_mode'),
      'blocking': _ref.read(blockPolicyProvider).copyWith(focusUntil: 0, emergencyUntil: 0).toJson(),
    });
  }

  /// Merges a backup into what is here. Returns how many rows were restored.
  Future<int> importJson(String text) async {
    final Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      throw const BackupException('This is not a complete backup file.');
    }
    if (data is! Map<String, dynamic> || data['format'] != _format || data['tables'] is! Map) {
      throw const BackupException('This file was not made by MindProtection.');
    }
    if ((data['version'] as num? ?? 0) > _version) {
      throw const BackupException('This backup was made by a newer version. Please update the app first.');
    }
    final tables = data['tables'] as Map<String, dynamic>;
    var count = 0;
    try {
      for (final (_, store) in _ref.read(cloudSyncNotifierProvider.notifier).stores) {
        final rows = tables[store.table];
        if (rows is List) count += await store.importRows([for (final row in rows) row as Map<String, dynamic>]);
      }
      if (data['gamification'] case final Map<String, dynamic> game) await _restoreGame(game);
      if (data['settings'] case final Map<String, dynamic> settings) {
        await _ref.read(appSettingsProvider.notifier).restore(settings);
      }
      if (data['blocking'] case final Map<String, dynamic> blocking) {
        final saved = BlockPolicy.fromJson(blocking);
        // A backup may add protection, but never take any away.
        await _ref.read(blockPolicyProvider.notifier).change((now) => now.isLoosenedBy(saved)
            ? now
            : saved.copyWith(focusUntil: now.focusUntil, emergencyUntil: now.emergencyUntil));
      }
    } on TypeError {
      throw const BackupException('A part of this backup is damaged.');
    } on FormatException {
      throw const BackupException('A part of this backup is damaged.');
    }
    return count;
  }

  static Map<String, dynamic> _gameToJson(GamificationModel m) => {
        'level': m.level,
        'xp': m.xp,
        'coins': m.coins,
        'focus_streak': m.focusStreak,
        'habit_streak': m.habitStreak,
        'last_focus_day': m.lastFocusDay?.toIso8601String(),
        'last_habit_day': m.lastHabitDay?.toIso8601String(),
        'claimed': m.claimedAchievementIds ?? const <String>[],
        'owned': m.ownedRewards ?? const <String>[],
        'freezes': m.streakFreezes ?? 0,
      };

  /// Points are not added up: the side with the higher level wins.
  Future<void> _restoreGame(Map<String, dynamic> json) async {
    final isar = _ref.read(isarProvider);
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    List<String> names(String key) => [for (final v in json[key] as List? ?? const []) '$v'];
    await isar.writeTxn(() async {
      final now = await isar.gamificationModels.get(1);
      final level = number('level').clamp(1, 1000);
      if (now != null && (now.level > level || now.level == level && now.xp >= number('xp'))) return;
      await isar.gamificationModels.put(GamificationModel()
        ..level = level
        ..xp = number('xp').clamp(0, level * 100 - 1)
        ..coins = number('coins').clamp(0, 1 << 30)
        ..focusStreak = number('focus_streak')
        ..habitStreak = number('habit_streak')
        ..lastFocusDay = DateTime.tryParse('${json['last_focus_day']}')
        ..lastHabitDay = DateTime.tryParse('${json['last_habit_day']}')
        ..lastCheckInDate = now?.lastCheckInDate
        ..claimedAchievementIds = names('claimed')
        ..ownedRewards = names('owned')
        ..streakFreezes = number('freezes').clamp(0, 3));
    });
  }

  Future<String> focusCsv() async => sessionsToCsv(await _ref.read(focusRepositoryProvider).all());

  static String sessionsToCsv(List<FocusSessionModel> sessions) => [
        'Start,Subject,Minutes,Deep focus,Finished',
        for (final s in [...sessions]..sort((a, b) => a.startTime.compareTo(b.startTime)))
          [
            s.startTime.toIso8601String().substring(0, 16).replaceFirst('T', ' '),
            csvCell(s.subject),
            s.durationMinutes,
            s.isDeepFocus ? 'yes' : 'no',
            s.isCompleted ? 'yes' : 'no',
          ].join(','),
      ].join('\r\n');

  /// Quotes a text. A leading sign that a spreadsheet would run as a formula is defused.
  static String csvCell(String value) {
    final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(value) ? "'$value" : value;
    return '"${safe.replaceAll('"', '""')}"';
  }
}

final dataExportServiceProvider = Provider<DataExportService>(DataExportService.new);

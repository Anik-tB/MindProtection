import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../../core/sync/synced_store.dart';
import '../../../habits/data/habit_math.dart';
import '../../data/models/gamification_model.dart';
import '../../domain/rewards.dart';

part 'gamification_notifier.g.dart';

class GamificationState {
  const GamificationState({
    this.level = 1,
    this.xp = 0,
    this.coins = 0,
    this.focusStreak = 0,
    this.habitStreak = 0,
    this.lastCheckInDate,
    this.claimedAchievementIds = const [],
    this.ownedRewards = const [],
    this.streakFreezes = 0,
  });

  final int level;
  final int xp;
  final int coins;

  /// Days in a row with a finished focus session.
  final int focusStreak;

  /// Days in a row with at least one habit done.
  final int habitStreak;
  final DateTime? lastCheckInDate;
  final List<String> claimedAchievementIds;
  final List<String> ownedRewards;
  final int streakFreezes;

  factory GamificationState.from(GamificationModel? m, DateTime now) {
    if (m == null) return const GamificationState();
    final freezes = m.streakFreezes ?? 0;
    return GamificationState(
      level: m.level,
      xp: m.xp,
      coins: m.coins,
      focusStreak: shownStreak(streak: m.focusStreak, last: m.lastFocusDay, now: now, freezes: freezes),
      habitStreak: shownStreak(streak: m.habitStreak, last: m.lastHabitDay, now: now, freezes: freezes),
      lastCheckInDate: m.lastCheckInDate,
      claimedAchievementIds: m.claimedAchievementIds ?? const [],
      ownedRewards: m.ownedRewards ?? const [],
      streakFreezes: freezes,
    );
  }
}

/// Points, coins and streaks. The database holds the truth: each change reads
/// the saved row and writes it in one step, so nothing is lost when two rewards
/// come at once or when no page is open.
@Riverpod(keepAlive: true)
class Gamification extends _$Gamification {
  Isar get _isar => ref.read(isarProvider);
  DateTime get _now => ref.read(clockProvider)();

  @override
  GamificationState build() {
    final isar = ref.watch(isarProvider);
    final changes = isar.gamificationModels.watchObject(1).listen(
          (row) => state = GamificationState.from(row, _now),
        );
    ref.onDispose(changes.cancel);
    return GamificationState.from(isar.gamificationModels.getSync(1), _now);
  }

  Future<T> _change<T>(T Function(GamificationModel row) change) async {
    final (row, result) = await _isar.writeTxn(() async {
      final row = await _isar.gamificationModels.get(1) ??
          (GamificationModel()
            ..level = 1
            ..xp = 0
            ..coins = 0
            ..focusStreak = 0
            ..habitStreak = 0);
      final result = change(row);
      await _isar.gamificationModels.put(row);
      return (row, result);
    });
    state = GamificationState.from(row, _now);
    return result;
  }

  static void _add(GamificationModel row, int xp, int coins) {
    final sum = addReward(level: row.level, xp: row.xp, coins: row.coins, addXp: xp, addCoins: coins);
    row
      ..level = sum.level
      ..xp = sum.xp
      ..coins = sum.coins;
  }

  Future<void> reward({int xp = 0, int coins = 0}) => _change((row) => _add(row, xp, coins));

  /// Gives a reward for [name] at most once a day. Returns false when it was
  /// given already, so ticking something on and off earns nothing more.
  Future<bool> rewardOncePerDay(String name, {int xp = 0, int coins = 0}) => _change((row) {
        final today = dayKey(_now);
        final given = row.rewardDay == today ? [...?row.rewardedToday] : <String>[];
        if (given.contains(name)) return false;
        row
          ..rewardDay = today
          ..rewardedToday = [...given, name];
        _add(row, xp, coins);
        return true;
      });

  bool canClaimDailyCheckIn() {
    final last = state.lastCheckInDate;
    return last == null || daysBetween(last, _now) != 0;
  }

  Future<Map<String, int>> claimDailyCheckIn() => _change((row) {
        final last = row.lastCheckInDate;
        if (last != null && daysBetween(last, _now) == 0) return {'xp': 0, 'coins': 0};
        final xp = 50 + row.level * 10, coins = 25 + row.level * 5;
        row.lastCheckInDate = _now;
        _add(row, xp, coins);
        return {'xp': xp, 'coins': coins};
      });

  /// Buys something once. Returns false when there are not enough coins.
  Future<bool> buy(String reward, int cost) => _change((row) {
        final owned = [...?row.ownedRewards];
        if (owned.contains(reward)) return true;
        if (row.coins < cost) return false;
        row
          ..coins -= cost
          ..ownedRewards = [...owned, reward];
        return true;
      });

  static const maxFreezes = 3;

  /// A freeze saves both streaks on one missed day.
  Future<bool> buyFreeze(int cost) => _change((row) {
        final have = row.streakFreezes ?? 0;
        if (row.coins < cost || have >= maxFreezes) return false;
        row
          ..coins -= cost
          ..streakFreezes = have + 1;
        return true;
      });

  Future<void> noteFocusDay() => _change((row) {
        final next = nextDayStreak(
            streak: row.focusStreak, last: row.lastFocusDay, now: _now, freezes: row.streakFreezes ?? 0);
        row
          ..focusStreak = next.streak
          ..streakFreezes = (row.streakFreezes ?? 0) - next.usedFreezes
          ..lastFocusDay = _now;
      });

  Future<void> noteHabitDay() => _change((row) {
        final next = nextDayStreak(
            streak: row.habitStreak, last: row.lastHabitDay, now: _now, freezes: row.streakFreezes ?? 0);
        row
          ..habitStreak = next.streak
          ..streakFreezes = (row.streakFreezes ?? 0) - next.usedFreezes
          ..lastHabitDay = _now;
      });

  Future<bool> claimAchievementReward(String badgeId, int xpReward, int coinReward) => _change((row) {
        final claimed = [...?row.claimedAchievementIds];
        if (claimed.contains(badgeId)) return false;
        row.claimedAchievementIds = [...claimed, badgeId];
        _add(row, xpReward, coinReward);
        return true;
      });
}

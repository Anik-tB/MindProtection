import 'package:isar/isar.dart';

part 'gamification_model.g.dart';

@collection
class GamificationModel {
  Id id = 1; // Always use ID = 1 for single row configuration

  late int level;

  late int xp;

  late int coins;

  late int focusStreak;

  late int habitStreak;

  DateTime? lastCheckInDate;

  List<String>? claimedAchievementIds;

  /// Rewards that were bought with coins.
  List<String>? ownedRewards;

  /// Saves the focus streak on one missed day each.
  int? streakFreezes;

  /// Names of rewards that may be given once a day, for [rewardDay].
  List<String>? rewardedToday;
  String? rewardDay;

  /// The last days that counted for the two streaks.
  DateTime? lastFocusDay;
  DateTime? lastHabitDay;
}

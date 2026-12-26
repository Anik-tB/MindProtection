import 'package:flutter_test/flutter_test.dart';
import 'package:mind_protection/features/blocking/data/models/block_policy.dart';
import 'package:mind_protection/features/dashboard/domain/progress_stats.dart';
import 'package:mind_protection/features/focus/data/models/focus_session_model.dart';
import 'package:mind_protection/features/focus/domain/timer_logic.dart';
import 'package:mind_protection/features/gamification/domain/achievements.dart';
import 'package:mind_protection/features/gamification/domain/rewards.dart';
import 'package:mind_protection/features/habits/data/habit_math.dart';
import 'package:mind_protection/features/recovery/data/models/recovery_event_model.dart';
import 'package:mind_protection/features/recovery/domain/trigger_stats.dart';
import 'package:mind_protection/features/wellbeing/data/models/wellbeing_model.dart';

final sunday = DateTime(2026, 12, 27, 15);

DateTime ago(int days, [int hour = 10]) => DateTime(sunday.year, sunday.month, sunday.day - days, hour);

FocusSessionModel session(DateTime start, int minutes, {bool done = true}) => FocusSessionModel()
  ..subject = 'x'
  ..startTime = start
  ..durationMinutes = minutes
  ..isDeepFocus = false
  ..isCompleted = done;

RecoveryEventModel event(String trigger, DateTime time, {bool relapse = false}) => RecoveryEventModel()
  ..trigger = trigger
  ..time = time
  ..isRelapse = relapse;

void main() {
  group('habit streaks', () {
    test('today does not break a daily streak while it is open', () {
      expect(HabitMath([ago(1), ago(2), ago(3)]).currentStreak(sunday), 3);
      expect(HabitMath([ago(0), ago(1)]).currentStreak(sunday), 2);
      expect(HabitMath([ago(2), ago(3)]).currentStreak(sunday), 0);
    });

    test('the hour and doubled entries do not matter', () {
      expect(HabitMath([ago(1, 23), ago(1, 1), ago(0, 0)]).currentStreak(sunday), 2);
      expect(HabitMath([ago(5), ago(4), ago(3), ago(1)]).longestStreak(), 3);
    });

    test('a habit for some days a week counts weeks', () {
      // This week (Monday 21 December): two times. The week before: three times.
      final days = [ago(0), ago(3), ago(7), ago(9), ago(11)];
      expect(HabitMath(days, timesPerWeek: 2).currentStreak(sunday), 2);
      expect(HabitMath(days, timesPerWeek: 3).currentStreak(sunday), 1);
      expect(HabitMath(days, timesPerWeek: 3).longestStreak(), 1);
    });
  });

  test('a freeze bridges a missed day, once', () {
    expect(nextDayStreak(streak: 5, last: ago(2), now: sunday, freezes: 1), (streak: 6, usedFreezes: 1));
    expect(nextDayStreak(streak: 5, last: ago(2), now: sunday, freezes: 0), (streak: 1, usedFreezes: 0));
    expect(nextDayStreak(streak: 5, last: ago(0), now: sunday, freezes: 0), (streak: 5, usedFreezes: 0));
    expect(shownStreak(streak: 5, last: ago(2), now: sunday, freezes: 0), 0);
    expect(shownStreak(streak: 5, last: ago(1), now: sunday, freezes: 0), 5);
  });

  test('one reward can lift more than one level', () {
    expect(addReward(level: 1, xp: 90, coins: 0, addXp: 210), (level: 3, xp: 0, coins: 100));
  });

  group('timer', () {
    final start = DateTime(2026, 12, 27, 9);
    test('goes by the clock, also when nothing ticked', () {
      final running = const FocusTimerState().start(start);
      expect(running.at(start.add(const Duration(minutes: 10))).durationSecondsRemaining, 900);
      expect(running.at(start.add(const Duration(hours: 3))).status, TimerStatus.completed);
    });

    test('a pause does not use up time', () {
      final paused = const FocusTimerState()
          .start(start)
          .at(start.add(const Duration(minutes: 5)))
          .copyWith(status: TimerStatus.paused);
      final again = paused.start(start.add(const Duration(hours: 1)));
      expect(again.at(start.add(const Duration(hours: 1, minutes: 19))).durationSecondsRemaining, 60);
      expect(again.startedAt, start);
    });

    test('survives being saved', () {
      final running = const FocusTimerState(subject: 'Maths', isDeepFocus: true).start(start);
      final back = FocusTimerState.fromJson(running.toJson());
      expect(back.toJson(), running.toJson());
    });

    test('every fourth break is a long one', () {
      expect(const FocusTimerState(finishedRounds: 3).nextMode, FocusMode.shortBreak);
      expect(const FocusTimerState(finishedRounds: 4).nextMode, FocusMode.longBreak);
      expect(const FocusTimerState(mode: FocusMode.longBreak).nextMode, FocusMode.pomodoro);
    });
  });

  group('block policy', () {
    const night = BlockSchedule(
        id: '1', title: 'Night', start: 22 * 60, end: 6 * 60, days: {7}, packages: {'a'});

    test('a window past midnight belongs to the day it starts on', () {
      expect(night.isRunning(DateTime(2026, 12, 27, 23)), isTrue); // Sunday
      expect(night.isRunning(DateTime(2026, 12, 28, 5)), isTrue); // Monday morning
      expect(night.isRunning(DateTime(2026, 12, 28, 6)), isFalse);
      expect(night.isRunning(DateTime(2026, 12, 27, 5)), isFalse); // Sunday morning
    });

    test('only taking protection away counts as loosening', () {
      const now = BlockPolicy(always: {'a'}, limits: {'b': 30}, adultFilter: true, schedules: [night]);
      expect(now.isLoosenedBy(now.copyWith(always: {'a', 'c'}, shortsFilter: true)), isFalse);
      expect(now.isLoosenedBy(now.copyWith(limits: {'b': 20})), isFalse);
      expect(now.isLoosenedBy(now.copyWith(limits: {'b': 40})), isTrue);
      expect(now.isLoosenedBy(now.copyWith(limits: {})), isTrue);
      expect(now.isLoosenedBy(now.copyWith(always: {})), isTrue);
      expect(now.isLoosenedBy(now.copyWith(adultFilter: false)), isTrue);
      expect(now.isLoosenedBy(now.copyWith(schedules: [night.copyWith(enabled: false)])), isTrue);
    });

    test('is the same after saving', () {
      const policy = BlockPolicy(
          always: {'a'}, focusUntil: 5, focusTitle: 'x', limits: {'b': 30}, schedules: [night], blockedSites: {'a.com'});
      expect(BlockPolicy.fromJson(policy.toJson()).toJson(), policy.toJson());
    });

    test('cleans addresses', () {
      expect(cleanSite('https://www.Example.com/page?x=1'), 'example.com');
      expect(cleanSite('m.reddit.com:443'), 'reddit.com');
      expect(cleanSite('hello'), isNull);
      expect(cleanSite('two words.com'), isNull);
    });
  });

  group('numbers of the dashboard', () {
    test('compare with the week before only when there was one', () {
      expect(ProgressStats(sessions: [session(ago(1), 60)], now: sunday).weekChange, isNull);
      expect(ProgressStats(sessions: [session(ago(1), 60), session(ago(8), 40)], now: sunday).weekChange, 50);
      expect(ProgressStats(sessions: [session(ago(1), 60, done: false)], now: sunday).lastWeek, List.filled(7, 0));
    });

    test('the score is 0 without anything done', () {
      final empty = ProgressStats(sessions: const [], now: sunday);
      expect(empty.focusScore(60), 0);
      expect(ProgressStats(sessions: [session(ago(0), 30)], now: sunday).focusScore(60), 50);
      expect(ProgressStats(sessions: [session(ago(0), 300)], now: sunday).focusScore(60), 100);
    });

    test('sleep is only compared with enough days', () {
      WellbeingLogModel night(int daysAgo, double hours) => WellbeingLogModel()
        ..date = ago(daysAgo)
        ..waterIntakeLiters = 0
        ..sleepDurationHours = hours
        ..moodRating = 3
        ..mindfulMinutes = 0;
      final logs = [night(1, 8), night(2, 8), night(3, 7.5), night(4, 5), night(5, 6)];
      final sessions = [session(ago(1), 60), session(ago(2), 60), session(ago(4), 20)];
      expect(ProgressStats(sessions: sessions, logs: logs, now: sunday).sleepAndFocus(), isNull);
      final result = ProgressStats(sessions: sessions, logs: [...logs, night(6, 4)], now: sunday).sleepAndFocus()!;
      expect(result.rested, 40);
      expect(result.short, closeTo(6.67, 0.01));
    });
  });

  test('a trigger is a pattern from the second time on', () {
    expect(TriggerStats([event('Stress', ago(1))]).topTrigger, isNull);
    final stats = TriggerStats([event('Stress', ago(1, 22)), event('stress ', ago(2, 23)), event('Boredom', ago(3))]);
    expect(stats.topTrigger, 'Stress');
    expect(stats.riskyHours, isNull);
    final many = TriggerStats([for (var i = 0; i < 5; i++) event('Late', ago(i, i.isEven ? 23 : 0))]);
    expect(many.riskyHours!.count, 5);
    expect({22, 23}, contains(many.riskyHours!.from));
  });

  test('days in a row for an achievement', () {
    expect(Progress.longestRun([ago(1), ago(2), ago(2, 20), ago(5)]), 2);
    expect(Progress.longestRun([]), 0);
    expect(kAchievements.map((a) => a.id).toSet(), hasLength(kAchievements.length));
  });
}

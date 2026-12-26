import 'package:flutter_test/flutter_test.dart';
import 'package:mind_protection/core/network/cloud_sync_notifier.dart';
import 'package:mind_protection/core/services/account_data_service.dart';
import 'package:mind_protection/core/services/data_export_service.dart';
import 'package:mind_protection/core/settings/app_settings.dart';
import 'package:mind_protection/features/blocking/presentation/viewmodels/app_blocker_notifier.dart';
import 'package:mind_protection/features/focus/presentation/viewmodels/focus_timer_notifier.dart';
import 'package:mind_protection/features/gamification/presentation/viewmodels/gamification_notifier.dart';
import 'package:mind_protection/features/habits/presentation/viewmodels/habit_notifier.dart';
import 'package:mind_protection/features/planner/presentation/viewmodels/task_notifier.dart';
import 'package:mind_protection/features/recovery/presentation/viewmodels/recovery_notifier.dart';
import 'package:mind_protection/features/wellbeing/presentation/viewmodels/wellbeing_notifier.dart';

import 'helpers/env.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a finished session is saved and rewarded once, and the block ends', () async {
    var now = DateTime(2026, 12, 27, 9);
    final c = await phone(prefs: {}, now: () => now);
    final timer = c.read(focusTimerProvider.notifier);
    await timer.start();
    expect(c.read(blockPolicyProvider).focusUntil, DateTime(2026, 12, 27, 9, 25).millisecondsSinceEpoch);
    now = now.add(const Duration(minutes: 30));
    await timer.tick();
    await timer.tick();
    final sessions = await c.read(focusRepositoryProvider).all();
    expect(sessions.single.durationMinutes, 25);
    expect(sessions.single.isCompleted, isTrue);
    expect(c.read(blockPolicyProvider).focusUntil, 0);
    expect(c.read(gamificationProvider).xp, 60);
    expect(c.read(gamificationProvider).focusStreak, 1);
    await timer.startNext();
    expect(c.read(focusTimerProvider).mode, FocusMode.shortBreak);
    await timer.reset();
  });

  test('a session that ended while the app was closed is counted at the next start', () async {
    var now = DateTime(2026, 12, 27, 9);
    final c = await phone(prefs: {}, now: () => now);
    await c.read(focusTimerProvider.notifier).start();
    now = now.add(const Duration(hours: 2));
    c.invalidate(focusTimerProvider);
    c.read(focusTimerProvider);
    await c.read(focusTimerProvider.notifier).tick();
    expect((await c.read(focusRepositoryProvider).all()).single.durationMinutes, 25);
  });

  test('stopping early keeps the minutes but earns nothing', () async {
    var now = DateTime(2026, 12, 27, 9);
    final c = await phone(prefs: {}, now: () => now);
    await c.read(focusTimerProvider.notifier).start();
    now = now.add(const Duration(minutes: 7));
    await c.read(focusTimerProvider.notifier).reset();
    final session = (await c.read(focusRepositoryProvider).all()).single;
    expect(session.durationMinutes, 7);
    expect(session.isCompleted, isFalse);
    expect(c.read(gamificationProvider).xp, 0);
  });

  test('ticking on and off earns once', () async {
    final c = await phone(prefs: {});
    final habits = c.read(habitListNotifierProvider.notifier);
    await habits.addHabit('Read');
    final id = (await c.read(habitRepositoryProvider).all()).single.id;
    expect((await habits.toggleDay(id))!.rewarded, isTrue);
    expect((await habits.toggleDay(id))!.done, isFalse);
    expect((await habits.toggleDay(id))!.rewarded, isFalse);
    expect(c.read(gamificationProvider).xp, 15);
    final tasks = c.read(taskListProvider.notifier);
    await tasks.addTask('T', scheduleTime: DateTime.now(), priority: 'Low');
    final task = (await c.read(taskRepositoryProvider).all()).single.id;
    for (var i = 0; i < 5; i++) {
      await tasks.toggleTask(task);
    }
    expect(c.read(gamificationProvider).xp, 35);
  });

  test('things bought stay bought, and coins are needed', () async {
    final c = await phone(prefs: {});
    final game = c.read(gamificationProvider.notifier);
    expect(await game.buy('theme:Ruby', 250), isFalse);
    await game.reward(coins: 300);
    expect(await game.buy('theme:Ruby', 250), isTrue);
    expect(await game.buy('theme:Ruby', 250), isTrue);
    expect(c.read(gamificationProvider).coins, 50);
    c.invalidate(gamificationProvider);
    expect(c.read(gamificationProvider).ownedRewards, ['theme:Ruby']);
  });

  test('a relapse starts the streak again and keeps the best one', () async {
    final c = await phone(prefs: {});
    final recovery = c.read(recoveryNotifierProvider.notifier);
    final repo = c.read(recoveryRepositoryProvider);
    expect((await repo.getOrCreate()).currentStreakDays, 0);
    await recovery.setStart(DateTime.now().subtract(const Duration(days: 12)));
    await recovery.reportRelapse('Stress', intensity: 8, note: ' ', plan: 'Walk');
    final row = await repo.getOrCreate();
    expect((row.currentStreakDays, row.longestStreakDays), (0, 12));
    final event = (await repo.events.all()).single;
    expect((event.trigger, event.note, event.plan, event.isRelapse), ('Stress', null, 'Walk', true));
    for (var i = 0; i < 5; i++) {
      await recovery.reportUrge('Boredom');
    }
    expect(c.read(gamificationProvider).xp, 60, reason: 'three urges a day are rewarded');
  });

  test('quick taps and a start at the same moment lose nothing', () async {
    final c = await phone(prefs: {});
    final wellbeing = c.read(wellbeingRepositoryProvider);
    await Future.wait([for (var i = 0; i < 6; i++) wellbeing.update((log) => log.waterIntakeLiters += 0.25)]);
    expect((await wellbeing.logFor(DateTime.now())).waterIntakeLiters, 1.5);
    final recovery = c.read(recoveryRepositoryProvider);
    await Future.wait([
      recovery.getOrCreate(),
      recovery.setStart(DateTime.now().subtract(const Duration(days: 12))),
      recovery.getOrCreate(),
    ]);
    expect((await recovery.all()).single.currentStreakDays, 12);
  });

  test('the recovery journal is only copied after a yes', () async {
    final cloud = FakeCloud();
    final c = await phone(prefs: {}, cloud: cloud.as('a'));
    await c.read(recoveryNotifierProvider.notifier).reportUrge('Boredom');
    await c.read(wellbeingNotifierProvider.notifier).addWater(0.5);
    expect(await c.read(cloudSyncNotifierProvider.notifier).syncAllRepositories(), isTrue);
    expect(cloud.tables.keys, isNot(contains('recovery_events')));
    expect(cloud.tables.keys, isNot(contains('sobriety')));
    expect(cloud.tables.keys, contains('wellbeing_logs'));
    await c.read(appSettingsProvider.notifier).set('sync_recovery', true);
    expect(await c.read(cloudSyncNotifierProvider.notifier).syncAllRepositories(), isTrue);
    expect(cloud.tables.keys, containsAll(['recovery_events', 'sobriety']));
  });

  test('a failed sync names what was not copied', () async {
    final cloud = FakeCloud()..isDown = true;
    final c = await phone(prefs: {}, cloud: cloud.as('a'));
    expect(await c.read(cloudSyncNotifierProvider.notifier).syncAllRepositories(), isFalse);
    expect(c.read(cloudSyncNotifierProvider).failed, contains('Tasks'));
    expect(c.read(cloudSyncNotifierProvider).lastSyncedAt, isNull);
  });

  test('the next person does not get the rows of the last one', () async {
    final c = await phone(prefs: {});
    final accounts = c.read(accountDataServiceProvider);
    final tasks = c.read(taskListProvider.notifier);
    await tasks.addTask('before the account', scheduleTime: DateTime.now(), priority: 'Low');
    await accounts.signedIn('a');
    expect(await c.read(taskRepositoryProvider).all(), hasLength(1), reason: 'taken along');
    await accounts.signedIn('a');
    expect(await c.read(taskRepositoryProvider).all(), hasLength(1));
    await accounts.signedIn('b');
    expect(await c.read(taskRepositoryProvider).all(), isEmpty);
  });

  test('a backup brings everything to another phone', () async {
    final old = await phone(prefs: {});
    await old.read(taskListProvider.notifier).addTask('T', scheduleTime: DateTime.now(), priority: 'Low');
    await old.read(habitListNotifierProvider.notifier).addHabit('H');
    await old.read(recoveryNotifierProvider.notifier).reportUrge('Boredom');
    await old.read(gamificationProvider.notifier).reward(xp: 500, coins: 70);
    await old.read(appSettingsProvider.notifier).set('user_profile_name', 'Rafi');
    await old.read(blockPolicyProvider.notifier).change((p) => p.copyWith(always: {'x'}));
    final text = await old.read(dataExportServiceProvider).exportJson();

    final fresh = await phone(prefs: {});
    final service = fresh.read(dataExportServiceProvider);
    expect(await service.importJson(text), greaterThanOrEqualTo(4));
    expect((await fresh.read(taskRepositoryProvider).all()).single.title, 'T');
    expect((await fresh.read(habitRepositoryProvider).all()).single.title, 'H');
    expect((await fresh.read(recoveryRepositoryProvider).events.all()).single.trigger, 'Boredom');
    expect(fresh.read(gamificationProvider).level, old.read(gamificationProvider).level);
    expect(fresh.read(appSettingsProvider).name, 'Rafi');
    expect(fresh.read(blockPolicyProvider).always, {'x'});
    expect(await service.importJson(text), 0, reason: 'a second time changes nothing');

    await fresh.read(blockPolicyProvider.notifier).change((p) => p.copyWith(always: {'x', 'y'}));
    await service.importJson(text);
    expect(fresh.read(blockPolicyProvider).always, {'x', 'y'}, reason: 'a backup takes no protection away');
  });

  test('other texts are refused with a reason', () async {
    final c = await phone(prefs: {});
    final service = c.read(dataExportServiceProvider);
    for (final text in ['', '{', '[]', '{"level": 99}', '{"format":"mindprotection-backup","version":99,"tables":{}}']) {
      await expectLater(service.importJson(text), throwsA(isA<BackupException>()), reason: text);
    }
    await expectLater(
        service.importJson('{"format":"mindprotection-backup","version":2,"tables":{"tasks":[5]}}'),
        throwsA(isA<BackupException>()));
  });

  test('a table keeps commas and does not run formulas', () {
    expect(DataExportService.csvCell('a, "b"'), '"a, ""b"""');
    expect(DataExportService.csvCell('=1+1'), '"\'=1+1"');
  });

  test('a repeated task moves on when it is done', () async {
    final c = await phone(prefs: {});
    final tasks = c.read(taskListProvider.notifier);
    await tasks.addTask('Daily', scheduleTime: DateTime.now(), priority: 'Low', repeat: 'daily');
    final repo = c.read(taskRepositoryProvider);
    await tasks.toggleTask((await repo.all()).single.id);
    final all = await repo.all();
    expect(all.where((t) => !t.isCompleted), hasLength(1));
    expect(all.firstWhere((t) => !t.isCompleted).scheduleTime.isAfter(DateTime.now()), isTrue);
  });
}

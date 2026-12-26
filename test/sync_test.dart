import 'package:flutter_test/flutter_test.dart';
import 'package:mind_protection/core/data_providers.dart';
import 'package:mind_protection/features/planner/data/repositories/task_repository.dart';
import 'package:mind_protection/features/planner/data/models/task_model.dart';
import 'package:mind_protection/features/wellbeing/data/repositories/wellbeing_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/env.dart';

TaskModel task(String title) => TaskModel()
  ..title = title
  ..scheduleTime = DateTime(2026, 12, 27, 9)
  ..priority = 'High'
  ..isCompleted = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeCloud cloud;

  /// The mocked settings are one store for all phones, so each phone starts
  /// from its own cursor by clearing it before a sync.
  Future<void> sync(TaskRepository repo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await repo.sync();
  }

  Future<TaskRepository> tasksOf(String user) async =>
      TaskRepository((await phone(prefs: {})).read(isarProvider), cloud.as(user));

  setUp(() => cloud = FakeCloud());

  test('two people can both have their first task', () async {
    final a = await tasksOf('a'), b = await tasksOf('b');
    await a.save(task('A1'));
    await b.save(task('B1'));
    await sync(a);
    await sync(b);
    expect(cloud.tables['tasks'], hasLength(2));
    expect((await a.all()).map((t) => t.title), ['A1']);
    expect((await b.all()).map((t) => t.title), ['B1']);
  });

  test('two phones of one person end with the same tasks', () async {
    final one = await tasksOf('a'), two = await tasksOf('a');
    await one.save(task('from one'));
    await two.save(task('from two'));
    await sync(one);
    await sync(two);
    await sync(one);
    expect((await one.all()).map((t) => t.title).toSet(), {'from one', 'from two'});
    expect((await two.all()).map((t) => t.title).toSet(), {'from one', 'from two'});
    expect(await one.waiting(), 0);
  });

  test('a task deleted on one phone does not come back', () async {
    final one = await tasksOf('a'), two = await tasksOf('a');
    await one.save(task('x'));
    await sync(one);
    await sync(two);
    await one.remove((await one.all()).single.id);
    await sync(one);
    await sync(two);
    expect(await two.all(), isEmpty);
    await sync(one);
    expect(await one.all(), isEmpty);
  });

  test('the later change wins', () async {
    final one = await tasksOf('a'), two = await tasksOf('a');
    await one.save(task('x'));
    await sync(one);
    await sync(two);
    await one.save((await one.all()).single..title = 'older');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await two.save((await two.all()).single..title = 'newer');
    await sync(two);
    await sync(one);
    await sync(two);
    expect((await one.all()).single.title, 'newer');
    expect((await two.all()).single.title, 'newer');
  });

  test('without a network nothing is lost and the failure is told', () async {
    final one = await tasksOf('a');
    cloud.isDown = true;
    await one.save(task('offline'));
    await expectLater(sync(one), throwsA(anything));
    expect((await one.all()).single.title, 'offline');
    expect(await one.waiting(), 1);
    cloud.isDown = false;
    await sync(one);
    expect(cloud.tables['tasks'], hasLength(1));
    expect(await one.waiting(), 0);
  });

  test('two phones share one wellbeing row for a day', () async {
    final now = DateTime.now();
    final phones = [
      for (var i = 0; i < 2; i++)
        WellbeingRepository((await phone(prefs: {})).read(isarProvider), cloud.as('a')),
    ];
    for (final (i, p) in phones.indexed) {
      await p.update((log) => log.waterIntakeLiters = 0.5 + i);
    }
    for (final p in [...phones, ...phones]) {
      await (await SharedPreferences.getInstance()).clear();
      await p.sync();
    }
    expect(cloud.tables.values.single, hasLength(1));
    expect((await phones[0].logFor(now)).waterIntakeLiters, 1.5);
    expect((await phones[1].logFor(now)).waterIntakeLiters, 1.5);
  });
}

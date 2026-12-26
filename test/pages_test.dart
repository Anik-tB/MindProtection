import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:mind_protection/core/network/supabase_auth_service.dart';
import 'package:mind_protection/core/settings/app_settings.dart';
import 'package:mind_protection/features/ai_coach/presentation/views/ai_coach_chat_view.dart';
import 'package:mind_protection/features/auth/presentation/views/data_info_view.dart';
import 'package:mind_protection/features/auth/presentation/views/login_view.dart';
import 'package:mind_protection/features/auth/presentation/views/profile_account_view.dart';
import 'package:mind_protection/features/auth/presentation/views/register_view.dart';
import 'package:mind_protection/features/blocking/data/models/block_policy.dart';
import 'package:mind_protection/features/blocking/presentation/viewmodels/app_blocker_notifier.dart';
import 'package:mind_protection/features/blocking/presentation/views/app_blocker_view.dart';
import 'package:mind_protection/features/blocking/presentation/views/app_picker_view.dart';
import 'package:mind_protection/features/blocking/presentation/views/scheduled_blocking_rules_view.dart';
import 'package:mind_protection/features/community/presentation/viewmodels/community_provider.dart';
import 'package:mind_protection/features/community/presentation/views/community_hub_view.dart';
import 'package:mind_protection/features/dashboard/presentation/views/main_navigation_shell.dart';
import 'package:mind_protection/features/focus/data/models/focus_session_model.dart';
import 'package:mind_protection/features/focus/presentation/viewmodels/focus_timer_notifier.dart';
import 'package:mind_protection/features/gamification/presentation/viewmodels/gamification_notifier.dart';
import 'package:mind_protection/features/gamification/presentation/views/achievements_vault_view.dart';
import 'package:mind_protection/features/habits/presentation/viewmodels/habit_notifier.dart';
import 'package:mind_protection/features/notifications/presentation/views/notification_vault_view.dart';
import 'package:mind_protection/features/notifications/presentation/views/notifications_reminders_view.dart';
import 'package:mind_protection/features/planner/presentation/viewmodels/goal_notifier.dart';
import 'package:mind_protection/features/planner/presentation/viewmodels/routine_notifier.dart';
import 'package:mind_protection/features/planner/presentation/viewmodels/task_notifier.dart';
import 'package:mind_protection/features/recovery/presentation/viewmodels/recovery_notifier.dart';
import 'package:mind_protection/features/recovery/presentation/views/emergency_sos_grounding_modal.dart';
import 'package:mind_protection/features/recovery/presentation/views/relapse_trigger_journal_modal.dart';
import 'package:mind_protection/features/security/presentation/viewmodels/pin_security_provider.dart';
import 'package:mind_protection/features/security/presentation/views/pin_verification_screen.dart';
import 'package:mind_protection/features/theme/presentation/views/theme_customizer_view.dart';
import 'package:mind_protection/features/wellbeing/presentation/viewmodels/wellbeing_notifier.dart';
import 'package:mind_protection/features/wellbeing/presentation/views/breathing_exercises_view.dart';
import 'package:mind_protection/features/wellbeing/presentation/views/guided_meditation_player_view.dart';
import 'package:mind_protection/main.dart';

import 'helpers/env.dart';

/// A signed-in server for the community page.
class FakeCommunity extends CommunitySupabaseService {
  @override
  String? get currentUserId => 'me';
  @override
  Future<String?> saveProfile({required String name, required String avatar, required int level, required bool share}) async =>
      'K7Q2M9XA';
  @override
  Future<List<Map<String, dynamic>>> fetchLeaderboard() async => [
        {'id': 'x', 'username': 'Somebody with a very long name indeed', 'avatar_url': '🦉', 'level': 12, 'focus_minutes': 640},
        {'id': 'me', 'username': 'Rafi', 'avatar_url': '🛡️', 'level': 3, 'focus_minutes': 95},
      ];
  @override
  Future<List<Map<String, dynamic>>> fetchBuddies() async => [
        {'id': 'b', 'username': 'Nila', 'avatar_url': '🔥', 'level': 5, 'state': 'buddy', 'minutes_today': 50, 'minutes_week': 300},
        {'id': 'c', 'username': 'Tanvir', 'avatar_url': '⚡', 'level': 2, 'state': 'asked_me'},
        {'id': 'd', 'username': 'Mitu', 'avatar_url': '🌱', 'level': 1, 'state': 'asked_by_me'},
      ];
  @override
  Future<List<Map<String, dynamic>>> fetchRoomCounts() async => [
        {'room_name': 'Deep Work', 'people': 3},
      ];
  @override
  Future<List<Map<String, dynamic>>> takeNudges() async => [
        {'username': 'Nila'},
      ];
}

/// Where to save pictures: flutter test --dart-define=SHOTS=/some/folder
const shots = String.fromEnvironment('SHOTS');

void main() {
  late ProviderContainer app;
  late Isar isar;

  setUpAll(() async {
    await loadFonts();
    isar = await openTestIsar();
  });

  Future<void> fill(ProviderContainer c) async {
    final now = DateTime.now();
    final sessions = c.read(focusRepositoryProvider);
    for (final (days, minutes, subject) in [
      (0, 25, 'Coding'), (1, 50, 'Maths'), (2, 75, 'Coding'), (4, 25, 'Reading'), (5, 100, 'Maths'), //
      (8, 60, 'Coding'), (10, 45, 'Reading'), (16, 90, 'Coding'), (24, 120, 'Maths'), (33, 30, 'Coding'),
    ]) {
      await sessions.save(FocusSessionModel()
        ..subject = subject
        ..startTime = DateTime(now.year, now.month, now.day - days, 9)
        ..durationMinutes = minutes
        ..isDeepFocus = true
        ..isCompleted = true);
    }
    final habits = c.read(habitListNotifierProvider.notifier);
    await habits.addHabit('Read 10 pages before bed', description: 'Instead of the phone');
    await habits.addHabit('Evening walk', timesPerWeek: 3);
    final id = (await c.read(habitRepositoryProvider).all()).first.id;
    for (final d in [1, 2, 3, 6]) {
      await habits.toggleDay(id, DateTime(now.year, now.month, now.day - d));
    }
    await c.read(taskListProvider.notifier).addTask('Finish the report', description: 'Chapter 3', scheduleTime: now, priority: 'High', repeat: 'weekly');
    await c.read(taskListProvider.notifier).addTask('A task with a name so long that it does not fit on one line', scheduleTime: now, priority: 'Low');
    await c.read(routineListProvider.notifier).addRoutine('Sunlight and stretching', 'Morning');
    await c.read(goalListProvider.notifier).addGoal('Run 5 km', true, now.add(const Duration(days: 20)));
    final wellbeing = c.read(wellbeingNotifierProvider.notifier);
    await wellbeing.addWater(1.25);
    await wellbeing.updateSleep(7.5);
    final recovery = c.read(recoveryNotifierProvider.notifier);
    await recovery.setStart(now.subtract(const Duration(days: 12)));
    for (final trigger in ['Boredom', 'Late night', 'Boredom', 'Stress', 'Boredom']) {
      await recovery.reportUrge(trigger, intensity: 6, feeling: 'Restless', note: 'Went outside');
    }
    await c.read(gamificationProvider.notifier).reward(xp: 300, coins: 120);
    await c.read(blockPolicyProvider.notifier).change((p) => p.copyWith(
          always: {'com.instagram.android'},
          limits: {'com.google.android.youtube': 45},
          blockedSites: {'example.com'},
          adultFilter: true,
          schedules: const [
            BlockSchedule(id: '1', title: 'Night', start: 1350, end: 390, days: {1, 2, 3, 4, 5, 6, 7}, packages: {'a', 'b'}),
          ],
        ));
  }

  Future<void> open(
    WidgetTester tester, {
    Widget? page,
    Size size = const Size(390, 844),
    double text = 1,
    Map<String, Object> prefs = const {'guest_mode': true, 'user_profile_name': 'Rafi'},
    bool filled = true,
    List<Override> overrides = const [],
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.runAsync(() async {
      await isar.writeTxn(isar.clear);
      app = await phone(prefs: prefs, overrides: overrides, isar: isar);
      if (filled) await fill(app);
    });
    await tester.pumpWidget(UncontrolledProviderScope(container: app, child: const MindProtectionApp()));
    if (page != null) {
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => page));
    }
    await settle(tester);
  }

  /// A test that always closes its app. All of them share one
  /// database, which is emptied before each.
  void testApp(String name, Future<void> Function(WidgetTester tester) body) => testWidgets(name, (tester) async {
        debugDisableShadows = false;
        try {
          await body(tester);
        } finally {
          // What was begun has to end, or the database stays locked.
          await settle(tester);
          await tester.pumpWidget(const SizedBox());
          await settle(tester);
          app.dispose();
          await tester.pump(const Duration(seconds: 5));
          debugDisableShadows = true;
        }
      }, timeout: const Timeout(Duration(seconds: 30)));

  Future<void> shoot(WidgetTester tester, String name) async {
    expect(tester.takeException(), isNull, reason: name);
    if (shots.isEmpty) return;
    await tester.runAsync(() async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      final image = await layer.toImage(tester.binding.renderViews.first.paintBounds);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  final pages = <String, Widget>{
    'login': const LoginView(),
    'register': const RegisterView(),
    'data': const DataInfoView(),
    'profile': const ProfileAccountView(),
    'blocker': const AppBlockerView(),
    'picker': const AppPickerView(title: 'Apps', chosen: {'com.reddit.frontpage'}),
    'schedules': const ScheduledBlockingRulesView(),
    'schedule_edit': const ScheduleEditor(
        rule: BlockSchedule(id: '1', title: 'Night', start: 1350, end: 390, days: {1, 2}, packages: {'a'})),
    'coach': const AiCoachChatView(),
    'achievements': const AchievementsVaultView(),
    'reminders': const NotificationsRemindersView(),
    'vault': const NotificationVaultView(),
    'urge': const RecoveryJournalView(isRelapse: false),
    'relapse': const RecoveryJournalView(isRelapse: true),
    'grounding': const Scaffold(body: EmergencySosGroundingModal()),
    'pin': const PinVerificationScreen(isModal: true),
    'colours': const ThemeCustomizerView(),
    'breathing': const BreathingExercisesView(),
    'meditation': const GuidedMeditationPlayerView(),
  };

  for (final MapEntry(key: name, value: page) in pages.entries) {
    testApp('$name fits on a phone', (tester) async {
      await open(tester, page: page);
      await shoot(tester, name);
    });
    testApp('$name fits on a small phone with large text', (tester) async {
      await open(tester, page: page, size: const Size(320, 600), text: 1.4);
      await shoot(tester, 'small_$name');
    });
  }

  for (final (size, text, prefix) in [(const Size(390, 844), 1.0, ''), (const Size(320, 600), 1.4, 'small_')]) {
    testApp('${prefix}the six main pages work', (tester) async {
      await open(tester, size: size, text: text);
      for (final (i, name) in ['home', 'focus', 'plan', 'habits', 'health', 'guard'].indexed) {
        app.read(navigationIndexProvider.notifier).state = i;
        await settle(tester);
        await shoot(tester, '$prefix$name');
        if (name == 'home') {
          await tester.tap(find.text('Analytics'));
          await settle(tester);
          await shoot(tester, '${prefix}analytics');
        }
        final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
        if (list.evaluate().isNotEmpty) {
          await tester.drag(list.last, const Offset(0, -650), warnIfMissed: false);
          await settle(tester);
          await shoot(tester, '$prefix${name}_below');
        }
      }
    });
  }

  testApp('an empty app has no made-up numbers', (tester) async {
    await open(tester, filled: false);
    await shoot(tester, 'empty_home');
    expect(find.textContaining('%'), findsWidgets);
    expect(find.text('0 days'), findsOneWidget);
    expect(find.textContaining('+12'), findsNothing);
    expect(find.text('No guard is switched on.'), findsWidgets);
    await tester.tap(find.text('Analytics'));
    await settle(tester);
    await shoot(tester, 'empty_analytics');
    expect(find.text('0 of 7'), findsOneWidget);
  });

  testApp('without a session or guest choice the login is shown', (tester) async {
    await open(tester, prefs: {}, filled: false, overrides: [authServiceProvider.overrideWithValue(_SignedOut())]);
    expect(find.byType(LoginView), findsOneWidget);
    await tester.ensureVisible(find.text('Use it without an account'));
    await tester.tap(find.text('Use it without an account'));
    await settle(tester);
    expect(find.byType(MainNavigationShell), findsOneWidget);
  });

  testApp('the community shows people, rooms and buddies', (tester) async {
    await open(tester, page: const CommunityHubView(), overrides: [
      communitySupabaseServiceProvider.overrideWithValue(FakeCommunity()),
    ]);
    await shoot(tester, 'community');
    expect(find.text('Rafi (you)'), findsOneWidget);
    for (final tab in ['Rooms', 'Buddies']) {
      await tester.tap(find.text(tab));
      await settle(tester);
      await shoot(tester, 'community_${tab.toLowerCase()}');
    }
    expect(find.text('K7Q2M9XA'), findsOneWidget);
  });

  testApp('the PIN covers the app at the start and after a while away', (tester) async {
    late String hash;
    await tester.runAsync(() async {
      final other = await phone(prefs: {}, isar: isar);
      await other.read(pinSecurityProvider.notifier).setPin('1234');
      hash = other.read(pinSecurityProvider).pinHash;
    });
    await open(tester, filled: false, prefs: {
      'guest_mode': true,
      'security_pin': hash,
      'security_startup_lock': true,
    });
    expect(find.text('Unlock MindProtection'), findsOneWidget);
    expect(find.byType(MainNavigationShell), findsNothing);
    await shoot(tester, 'lock');
    for (final digit in ['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    // Checking a PIN is slow on purpose.
    for (var i = 0; i < 20 && find.byType(PinVerificationScreen).evaluate().isNotEmpty; i++) {
      await settle(tester);
    }
    expect(find.byType(MainNavigationShell), findsOneWidget);
  });

  testApp('another palette changes the whole app', (tester) async {
    await open(tester, page: const ThemeCustomizerView());
    await tester.tap(find.text('Ocean'));
    await settle(tester);
    await shoot(tester, 'colours_ocean');
    expect(app.read(sharedPreferencesProvider).getString('theme_palette'), 'Ocean');
    await tester.tap(find.text('Emerald'));
    await settle(tester);
    expect(find.textContaining('Buy Emerald'), findsOneWidget);
    await tester.tap(find.text('Buy'));
    await settle(tester);
    expect(app.read(gamificationProvider).ownedRewards, ['theme:Emerald']);
  });

  testApp('the shield covers the guard page and ends early only after a question', (tester) async {
    await open(tester);
    await tester.runAsync(() => startShield(app.read(blockPolicyProvider.notifier)));
    app.read(navigationIndexProvider.notifier).state = 5;
    await settle(tester);
    await shoot(tester, 'shield');
    expect(find.text('Emergency Shield'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('End earlier'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('End earlier'));
    await settle(tester);
    await tester.tap(find.text('End it'));
    await settle(tester);
    expect(app.read(blockPolicyProvider).emergencyUntil, 0);
  });
}

class _SignedOut extends SupabaseAuthService {
  @override
  bool get isAvailable => true;
}

/// The database answers outside of the test clock, so both have to move on.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

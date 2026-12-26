import 'dart:async';
import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data_providers.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/sync/synced_store.dart';
import '../../../blocking/presentation/viewmodels/app_blocker_notifier.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../../notifications/data/services/notification_service.dart';
import '../../data/models/focus_session_model.dart';
import '../../data/repositories/focus_repository.dart';
import '../../domain/timer_logic.dart';

export '../../domain/timer_logic.dart';

part 'focus_timer_notifier.g.dart';

@Riverpod(keepAlive: true)
FocusRepository focusRepository(FocusRepositoryRef ref) =>
    FocusRepository(ref.watch(isarProvider), ref.watch(cloudStoreProvider));

@riverpod
Stream<List<FocusSessionModel>> focusSessionList(FocusSessionListRef ref) =>
    ref.watch(focusRepositoryProvider).watchFocusSessions();

@Riverpod(keepAlive: true)
class FocusTimer extends _$FocusTimer {
  static const _key = 'focus_timer';
  static const _alarmId = 3001;

  Timer? _timer;
  bool _finishing = false;

  DateTime get _now => ref.read(clockProvider)();

  @override
  FocusTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    if (saved == null) return const FocusTimerState();
    FocusTimerState last;
    try {
      last = FocusTimerState.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } on FormatException {
      return const FocusTimerState();
    }
    final now = ref.read(clockProvider)();
    // The count for the long break begins again each day.
    if (last.startedAt != null && daysBetween(last.startedAt!, now) > 0) last = last.copyWith(finishedRounds: 0);
    if (last.status == TimerStatus.completed) return last.cleared();
    if (last.status == TimerStatus.running) {
      // The app was closed during the session. A session that ended meanwhile
      // is finished by the first tick.
      _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => tick());
    }
    return last.status == TimerStatus.running && !last.isStopwatch && !last.anchor!.isAfter(now)
        ? last.copyWith(durationSecondsRemaining: 0)
        : last.at(now);
  }

  Future<void> _set(FocusTimerState next) async {
    state = next;
    await ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(next.toJson()));
  }

  bool get _isOpen => state.status == TimerStatus.running || state.status == TimerStatus.paused;

  /// Not while a session is open: it has to be ended first.
  Future<void> setMode(FocusMode mode) async {
    if (_isOpen) return;
    await _set(state.inMode(mode));
  }

  Future<void> setCustomDuration(int seconds) async {
    if (state.mode != FocusMode.custom || _isOpen) return;
    final value = seconds.clamp(60, 12 * 3600);
    await _set(state.copyWith(totalDurationSeconds: value, durationSecondsRemaining: value));
  }

  Future<void> setSubject(String subject) => _set(state.copyWith(subject: subject));

  Future<void> toggleDeepFocus() async {
    // Switching it off would be the way around the exit question.
    if (_isOpen && state.isDeepFocus) return;
    await _set(state.copyWith(isDeepFocus: !state.isDeepFocus));
  }

  Future<void> start() async {
    if (state.status == TimerStatus.running) return;
    final ready = state.status == TimerStatus.completed ? state.cleared() : state;
    await _set(ready.start(_now));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => tick());
    final end = state.isStopwatch ? _now.add(const Duration(hours: 12)) : state.anchor!;
    if (state.isWork) {
      await ref.read(blockPolicyProvider.notifier).startFocus(end, _subject);
    }
    if (!state.isStopwatch) {
      await NotificationService.scheduleOnce(
        id: _alarmId,
        title: state.isWork ? 'Session finished' : 'The break is over',
        body: state.isWork ? '$_subject: ${state.totalDurationSeconds ~/ 60} minutes done.' : 'Ready for the next round?',
        at: end,
      );
    }
  }

  String get _subject => state.subject.trim().isEmpty ? 'General' : state.subject.trim();

  Future<void> resume() => start();

  Future<void> pause() async {
    if (state.status != TimerStatus.running) return;
    await _halt();
    await _set(state.at(_now).copyWith(status: TimerStatus.paused));
  }

  Future<void> _halt() async {
    _timer?.cancel();
    await ref.read(blockPolicyProvider.notifier).endFocus();
    await NotificationService.cancelReminder(_alarmId);
  }

  /// Ends the session early. The minutes that were done are kept in the history
  /// as an unfinished session, without a reward.
  Future<void> reset() async {
    await _halt();
    final last = state.at(_now);
    final minutes = last.isStopwatch
        ? last.durationSecondsRemaining ~/ 60
        : (last.totalDurationSeconds - last.durationSecondsRemaining) ~/ 60;
    if (last.isWork && last.startedAt != null && minutes >= 1 && last.status != TimerStatus.completed) {
      await _save(last, minutes, completed: false);
    }
    await _set(last.cleared());
  }

  Future<void> _save(FocusTimerState session, int minutes, {required bool completed}) =>
      ref.read(focusRepositoryProvider).save(FocusSessionModel()
        ..subject = session.subject.trim().isEmpty ? 'General' : session.subject.trim()
        ..startTime = session.startedAt!
        ..durationMinutes = minutes
        ..isDeepFocus = session.isDeepFocus
        ..isCompleted = completed);

  Future<void> finishStopwatch() async {
    if (!state.isStopwatch || state.startedAt == null) return;
    await _halt();
    final last = state.at(_now);
    final minutes = last.durationSecondsRemaining ~/ 60;
    if (minutes >= 1) await _complete(last, minutes, base: 5);
    await _set(last.cleared());
  }

  Future<void> _complete(FocusTimerState session, int minutes, {required int base}) async {
    await _save(session, minutes, completed: true);
    final game = ref.read(gamificationProvider.notifier);
    await game.reward(xp: minutes * 2 + base, coins: minutes ~/ 2);
    await game.noteFocusDay();
  }

  /// Called twice a second while the timer runs.
  Future<void> tick() async {
    if (_finishing || state.status != TimerStatus.running) return;
    final next = state.at(_now);
    if (next.status != TimerStatus.completed) {
      if (next.durationSecondsRemaining != state.durationSecondsRemaining) state = next;
      return;
    }
    _finishing = true;
    try {
      _timer?.cancel();
      // Saved first: if the app is closed now, the session is not counted twice.
      await _set(next.copyWith(finishedRounds: next.finishedRounds + (next.isWork ? 1 : 0)));
      await ref.read(blockPolicyProvider.notifier).endFocus();
      if (next.isWork) await _complete(next, next.totalDurationSeconds ~/ 60, base: 10);
    } finally {
      _finishing = false;
    }
  }

  /// Goes on to the break, or back to work.
  Future<void> startNext() async {
    if (state.status != TimerStatus.completed) return;
    await _set(state.inMode(state.nextMode));
    await start();
  }
}

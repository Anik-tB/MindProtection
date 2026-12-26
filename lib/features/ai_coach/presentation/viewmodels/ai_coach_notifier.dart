import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../dashboard/domain/progress_stats.dart';
import '../../../focus/presentation/viewmodels/focus_timer_notifier.dart';
import '../../../habits/presentation/viewmodels/habit_notifier.dart';
import '../../../planner/presentation/viewmodels/task_notifier.dart';
import '../../../recovery/domain/trigger_stats.dart';
import '../../../recovery/presentation/viewmodels/recovery_notifier.dart';
import '../../../wellbeing/presentation/viewmodels/wellbeing_notifier.dart';
import '../../data/models/ai_message_model.dart';
import '../../domain/services/ai_coach_service.dart';

class AiCoachState {
  const AiCoachState({required this.messages, this.isSending = false, this.problem});

  final List<AiMessage> messages;
  final bool isSending;

  /// Why the last answer came from the phone although a key is set.
  final String? problem;
}

final aiCoachServiceProvider = Provider<AiCoachService>((ref) => AiCoachService());

class AiCoachNotifier extends StateNotifier<AiCoachState> {
  AiCoachNotifier(this._ref) : super(AiCoachState(messages: _load(_ref)));

  final Ref _ref;
  static const _historyKey = 'ai_coach_chat_history';
  static const keyKey = 'gemini_api_key';
  static const modelKey = 'gemini_model';
  static const _maxMessages = 200;

  static AiMessage _message(String text, {required bool isUser}) =>
      AiMessage(id: const Uuid().v4(), content: text, isUser: isUser, timestamp: DateTime.now());

  static List<AiMessage> _welcome() => [
        _message(
          'Welcome. I am your coach for focus, habits and difficult moments. What are you facing today?',
          isUser: false,
        ),
      ];

  static List<AiMessage> _load(Ref ref) {
    final saved = ref.read(sharedPreferencesProvider).getString(_historyKey);
    if (saved == null) return _welcome();
    try {
      final list = [
        for (final m in jsonDecode(saved) as List) AiMessage.fromJson(m as Map<String, dynamic>),
      ];
      return list.isEmpty ? _welcome() : list;
    } on Object {
      return _welcome();
    }
  }

  Future<void> _show(List<AiMessage> messages, {bool sending = false, String? problem}) async {
    final kept = messages.length > _maxMessages ? messages.sublist(messages.length - _maxMessages) : messages;
    state = AiCoachState(messages: kept, isSending: sending, problem: problem);
    await _ref
        .read(sharedPreferencesProvider)
        .setString(_historyKey, jsonEncode([for (final m in kept) m.toJson()]));
  }

  Future<CoachContext> _context() async {
    final settings = _ref.read(appSettingsProvider);
    final now = DateTime.now();
    final habits = await _ref.read(habitRepositoryProvider).all();
    final stats = ProgressStats(
      sessions: await _ref.read(focusRepositoryProvider).all(),
      habits: habits,
      now: now,
    );
    final log = await _ref.read(wellbeingRepositoryProvider).logFor(now);
    final recovery = _ref.read(recoveryRepositoryProvider);
    final open = (await _ref.read(taskRepositoryProvider).all()).where((t) => !t.isCompleted).toList()
      ..sort((a, b) => a.scheduleTime.compareTo(b.scheduleTime));
    return CoachContext(
      name: settings.name,
      streakDays: (await recovery.getOrCreate()).currentStreakDays,
      focusMinutes: stats.minutesToday,
      focusGoal: settings.focusGoalMinutes,
      focusScore: stats.focusScore(settings.focusGoalMinutes),
      sleepHours: log.sleepDurationHours,
      waterLiters: log.waterIntakeLiters,
      waterGoal: settings.waterGoalLiters,
      mood: log.moodLogged == true ? log.moodRating : null,
      topTrigger: TriggerStats(await recovery.events.all()).topTrigger,
      openTask: open.firstOrNull?.title,
    );
  }

  Future<void> sendMessage(String text) async {
    final question = text.trim();
    if (question.isEmpty || state.isSending) return;
    final before = state.messages;
    await _show([...before, _message(question, isUser: true)], sending: true);
    final prefs = _ref.read(sharedPreferencesProvider);
    try {
      final reply = await _ref.read(aiCoachServiceProvider).reply(
            message: question,
            context: await _context(),
            history: before,
            apiKey: prefs.getString(keyKey) ?? '',
            model: prefs.getString(modelKey) ?? AiCoachService.defaultModel,
            shareStats: _ref.read(appSettingsProvider).shareStatsWithAi,
          );
      if (!mounted) return;
      await _show([...state.messages, _message(reply.text, isUser: false)], problem: reply.problem);
    } on Object catch (e) {
      if (!mounted) return;
      await _show(state.messages, problem: 'No answer: $e');
    }
  }

  Future<void> clearHistory() async {
    state = AiCoachState(messages: _welcome());
    await _ref.read(sharedPreferencesProvider).remove(_historyKey);
  }
}

final aiCoachProvider = StateNotifierProvider<AiCoachNotifier, AiCoachState>(AiCoachNotifier.new);

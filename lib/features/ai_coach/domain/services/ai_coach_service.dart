import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/models/ai_message_model.dart';

/// Today's numbers, for a more useful answer.
class CoachContext {
  const CoachContext({
    required this.streakDays,
    required this.focusScore,
    required this.focusMinutes,
    required this.focusGoal,
    required this.sleepHours,
    required this.waterLiters,
    required this.waterGoal,
    required this.mood,
    required this.name,
    this.topTrigger,
    this.openTask,
  });

  final int streakDays;
  final int focusScore;
  final int focusMinutes;
  final int focusGoal;
  final double sleepHours;
  final double waterLiters;
  final double waterGoal;

  /// 1 to 5, or null when it was not logged today.
  final int? mood;
  final String name;

  /// What caused most urges, from the journal.
  final String? topTrigger;
  final String? openTask;
}

class CoachReply {
  const CoachReply(this.text, {this.fromAi = false, this.problem});
  final String text;
  final bool fromAi;

  /// Why the online model did not answer.
  final String? problem;
}

/// Answers from fixed rules on the phone or, with an own key, from Gemini.
class AiCoachService {
  AiCoachService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const defaultModel = 'gemini-flash-latest';

  static final _crisis = RegExp(
    r"\b(suicid\w*|kill (myself|me)|end (my|this) life|want to die|don'?t want to (live|be alive)|"
    r"self[- ]?harm\w*|hurt(ing)? myself|cut(ting)? myself|no reason to live|better off dead)\b",
    caseSensitive: false,
  );

  static bool isCrisis(String text) => _crisis.hasMatch(text.replaceAll('’', "'"));

  /// This one never comes from a model and never depends on the network.
  static const crisisReply =
      'I am really sorry that it is this hard right now. I am only an app, and you deserve a person at your side.\n\n'
      '**If you are in danger, call your emergency number now** (999 in Bangladesh and the UK, 112 in the EU, 911 in the USA).\n\n'
      '**To talk to somebody:** in Bangladesh Kaan Pete Roi helps with emotional distress; for other countries see '
      'findahelpline.com.\n\nIs there somebody near you whom you can tell this now? You do not have to explain everything. '
      '"I am not okay, please stay with me" is enough.';

  Future<CoachReply> reply({
    required String message,
    required CoachContext context,
    List<AiMessage> history = const [],
    String apiKey = '',
    String model = defaultModel,
    bool shareStats = false,
  }) async {
    if (isCrisis(message)) return const CoachReply(crisisReply);
    if (apiKey.trim().isEmpty) return CoachReply(localReply(message, context));
    try {
      return CoachReply(await _ask(message, context, history, apiKey.trim(), model, shareStats), fromAi: true);
    } on _CoachProblem catch (e) {
      return CoachReply(localReply(message, context), problem: e.message);
    } on TimeoutException {
      return CoachReply(localReply(message, context), problem: 'Gemini took too long.');
    } on http.ClientException {
      return CoachReply(localReply(message, context), problem: 'There is no connection to Gemini.');
    }
  }

  Future<String> _ask(
    String message,
    CoachContext c,
    List<AiMessage> history,
    String key,
    String model,
    bool shareStats,
  ) async {
    final about = StringBuffer(
      'You are the coach in an app for focus, habits and digital wellbeing. Answer in the language of the user, warmly '
      'and in at most five sentences. Give one concrete next step. For an urge, offer a short breathing or grounding '
      'exercise. Never shame. You are no doctor: for illness or danger, point to professional help.',
    );
    if (shareStats) {
      about.write(' Today: ${c.focusMinutes} of ${c.focusGoal} focus minutes, score ${c.focusScore} of 100, '
          'recovery streak ${c.streakDays} days, sleep ${c.sleepHours > 0 ? '${c.sleepHours} h' : 'not logged'}, '
          'water ${c.waterLiters} of ${c.waterGoal} l, mood ${c.mood == null ? 'not logged' : '${c.mood} of 5'}.');
      if (c.topTrigger != null) about.write(' Most common trigger: ${c.topTrigger}.');
    }
    // The model wants the turns to alternate and to begin with the user.
    final turns = <({bool user, String text})>[];
    for (final m in [...history.reversed.take(10).toList().reversed.map((m) => (user: m.isUser, text: m.content)), (user: true, text: message)]) {
      if (turns.isEmpty && !m.user) continue;
      if (turns.isNotEmpty && turns.last.user == m.user) turns.removeLast();
      turns.add(m);
    }
    final response = await _client
        .post(
          Uri.https('generativelanguage.googleapis.com', '/v1beta/models/$model:generateContent'),
          // In a header and not in the address, which may end up in logs.
          headers: {'content-type': 'application/json', 'x-goog-api-key': key},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': about.toString()},
              ],
            },
            'contents': [
              for (final t in turns)
                {
                  'role': t.user ? 'user' : 'model',
                  'parts': [
                    {'text': t.text},
                  ],
                },
            ],
            'generationConfig': {'maxOutputTokens': 2048},
          }),
        )
        .timeout(const Duration(seconds: 40));
    if (response.statusCode != 200) {
      throw _CoachProblem(switch (response.statusCode) {
        400 || 401 || 403 => 'Gemini did not accept the key.',
        404 => 'Gemini does not know the model "$model".',
        429 => 'The limit of your Gemini key is used up for now.',
        _ => 'Gemini has a problem (${response.statusCode}).',
      });
    }
    final Object? data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const _CoachProblem('Gemini sent an answer that could not be read.');
    }
    if (data case {'candidates': [{'content': {'parts': final List<dynamic> parts}}, ...]}) {
      final text = parts.map((p) => p is Map && p['thought'] != true ? p['text'] ?? '' : '').join().trim();
      if (text.isNotEmpty) return text;
    }
    throw const _CoachProblem('Gemini gave no answer.');
  }

  /// Answers without a network. Only numbers that were logged are used.
  static String localReply(String message, CoachContext c) {
    final text = message.toLowerCase();
    bool has(String words) => RegExp('\\b(?:$words)').hasMatch(text);

    if (has('urge|relaps|slip|porn|trigger|scroll|crav|tempt|addict')) {
      final streak = c.streakDays > 0
          ? 'You have protected **${c.streakDays} ${c.streakDays == 1 ? 'day' : 'days'}** already. '
          : 'Every start counts, this one too. ';
      final trigger = c.topTrigger == null ? '' : ' Your journal says that **${c.topTrigger}** is often the cause. Is it so now?';
      return 'An urge is like a wave, **${c.name}**: it rises, peaks and passes, mostly within 15 minutes. $streak'
          'Put the phone out of reach, or start the **Emergency Shield** in the Recovery tab, and do three minutes of '
          '**Box Breathing** in the Health tab.$trigger';
    }
    if (has('status|stats|progress|how am i|report|summary')) {
      return [
        'Your day so far, **${c.name}**:',
        '- **Focus:** ${c.focusMinutes} of ${c.focusGoal} minutes (score ${c.focusScore} of 100)',
        '- **Recovery streak:** ${c.streakDays} days',
        '- **Sleep:** ${c.sleepHours > 0 ? '${c.sleepHours.toStringAsFixed(1)} hours' : 'not logged yet'}',
        '- **Water:** ${c.waterLiters.toStringAsFixed(1)} of ${c.waterGoal.toStringAsFixed(1)} l',
        '- **Mood:** ${c.mood == null ? 'not logged yet' : '${c.mood} of 5'}',
      ].join('\n');
    }
    if (has('focus|study|stud|work|productiv|distract|concentrat|exam')) {
      final left = c.focusGoal - c.focusMinutes;
      final task = c.openTask == null ? '' : ' A good candidate from your planner: **${c.openTask}**.';
      if (left > 0) {
        return 'You have **${c.focusMinutes} minutes** today, and $left are left to your goal. Take one task, start a '
            '25-minute **Pomodoro** and switch on **Deep Focus** if you tend to stop early.$task';
      }
      return 'You reached your goal with **${c.focusMinutes} minutes** today. Take a real break: look at something far '
          'away, move, drink. More is not always better.';
    }
    if (has('sleep|tired|fatigue|rest|insomnia|exhaust')) {
      final logged = c.sleepHours > 0 ? 'You logged **${c.sleepHours.toStringAsFixed(1)} hours**. ' : '';
      final advice = c.sleepHours > 0 && c.sleepHours < 7
          ? 'After a short night it is harder to resist impulses, so plan an easier day. '
          : '';
      return '$logged${advice}Most adults need seven to nine hours. What helps most: the same time to get up every day, '
          'and the phone charging outside the bedroom. A blocking schedule for the night can remind you.';
    }
    if (has('water|drink|hydrat|thirst')) {
      return c.waterLiters < c.waterGoal
          ? 'You have logged **${c.waterLiters.toStringAsFixed(1)} l** of your ${c.waterGoal.toStringAsFixed(1)} l. Get a glass now and log it.'
          : 'You reached your goal with **${c.waterLiters.toStringAsFixed(1)} l**. Well done.';
    }
    if (has('mood|feel|sad|depress|anxi|angry|stress|lonely|alone|overwhelm|panic')) {
      return 'Thank you for saying it. Try to name the feeling in one word, without judging it. Then choose something '
          'small: five minutes outside without headphones, a breathing exercise, or a message to somebody you trust. If '
          'this has lasted for more than two weeks, please talk to a doctor or a counsellor. That is a strong step, not a weak one.';
    }
    return 'Hello **${c.name}**. You can ask me about focus, urges, sleep, water or your mood, or for a **status report** '
        'of your day. What is on your mind?';
  }
}

class _CoachProblem implements Exception {
  const _CoachProblem(this.message);
  final String message;
}

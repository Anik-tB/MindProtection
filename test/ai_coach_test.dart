import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mind_protection/features/ai_coach/data/models/ai_message_model.dart';
import 'package:mind_protection/features/ai_coach/domain/services/ai_coach_service.dart';

CoachContext context({int streak = 5, int minutes = 10, double sleep = 5, double water = 1, int? mood}) => CoachContext(
      name: 'Rafi',
      streakDays: streak,
      focusScore: 20,
      focusMinutes: minutes,
      focusGoal: 60,
      sleepHours: sleep,
      waterLiters: water,
      waterGoal: 2,
      mood: mood,
      topTrigger: 'Boredom',
    );

void main() {
  String local(String text, [CoachContext? c]) => AiCoachService.localReply(text, c ?? context());

  test('answers from the phone with real numbers', () {
    expect(local('I have a strong urge to scroll'), allOf(contains('5 days'), contains('Emergency Shield'), contains('Boredom')));
    expect(local('Help me study'), allOf(contains('10 minutes'), contains('Pomodoro')));
    expect(local('I am so tired'), contains('5.0 hours'));
    expect(local('status report'), allOf(contains('10 of 60'), contains('not logged yet')));
    expect(local('status', context(sleep: 0)), contains('**Sleep:** not logged yet'));
  });

  test('a crisis never goes to the model', () async {
    var asked = false;
    final service = AiCoachService(client: MockClient((_) async {
      asked = true;
      return http.Response('{}', 200);
    }));
    for (final text in ['I want to kill myself', 'i don’t want to live anymore', 'thinking about suicide', 'I keep cutting myself']) {
      final reply = await service.reply(message: text, context: context(), apiKey: 'k');
      expect(reply.text, AiCoachService.crisisReply, reason: text);
    }
    expect(asked, isFalse);
    expect(AiCoachService.isCrisis('this homework is killing me'), isFalse);
  });

  test('the key is in a header, and numbers are only sent after a yes', () async {
    final bodies = <String>[];
    final service = AiCoachService(client: MockClient((request) async {
      expect(request.url.toString(), isNot(contains('secret')));
      expect(request.headers['x-goog-api-key'], 'secret');
      bodies.add(request.body);
      return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'hidden', 'thought': true},
                    {'text': 'Hello'},
                  ],
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    }));
    final history = [
      AiMessage(id: '1', content: 'Welcome', isUser: false, timestamp: DateTime(2026)),
      AiMessage(id: '2', content: 'Hi', isUser: true, timestamp: DateTime(2026)),
      AiMessage(id: '3', content: 'Hello', isUser: false, timestamp: DateTime(2026)),
    ];
    final reply = await service.reply(message: 'A question', context: context(), history: history, apiKey: 'secret');
    expect(reply.text, 'Hello');
    expect(reply.fromAi, isTrue);
    expect(bodies.single, isNot(contains('recovery streak 5')));
    final turns = (jsonDecode(bodies.single) as Map)['contents'] as List;
    expect(turns.map((t) => (t as Map)['role']), ['user', 'model', 'user']);
    await service.reply(message: 'A question', context: context(), apiKey: 'secret', shareStats: true);
    expect(bodies.last, contains('recovery streak 5'));
  });

  test('says why the model did not answer', () async {
    final service = AiCoachService(client: MockClient((_) async => http.Response('no', 429)));
    final reply = await service.reply(message: 'Help me study', context: context(), apiKey: 'k');
    expect(reply.fromAi, isFalse);
    expect(reply.problem, contains('limit'));
    expect(reply.text, contains('Pomodoro'));
  });
}

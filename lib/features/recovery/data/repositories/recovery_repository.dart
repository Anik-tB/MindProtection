import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../models/recovery_event_model.dart';
import '../models/sobriety_model.dart';

/// The journal of urges and relapses.
class RecoveryEventRepository extends SyncedStore<RecoveryEventModel> {
  RecoveryEventRepository(super.isar, super.cloud);

  @override
  String get table => 'recovery_events';

  @override
  IsarCollection<RecoveryEventModel> get rows => isar.recoveryEventModels;

  Stream<List<RecoveryEventModel>> watchNewestFirst() =>
      watch().map((list) => list..sort((a, b) => b.time.compareTo(a.time)));

  @override
  Map<String, dynamic> toCloud(RecoveryEventModel r) => {
    'happened_at': r.time.toUtc().toIso8601String(),
    'is_relapse': r.isRelapse,
    'trigger': r.trigger,
    'intensity': r.intensity,
    'feeling': r.feeling,
    'note': r.note,
    'plan': r.plan,
  };

  @override
  RecoveryEventModel fromCloud(Map<String, dynamic> d, RecoveryEventModel? r) => (r ?? RecoveryEventModel())
    ..time = DateTime.parse(d['happened_at'] as String).toLocal()
    ..isRelapse = d['is_relapse'] == true
    ..trigger = d['trigger'] as String? ?? ''
    ..intensity = (d['intensity'] as num?)?.toInt()
    ..feeling = d['feeling'] as String?
    ..note = d['note'] as String?
    ..plan = d['plan'] as String?;
}

/// The start of the present streak and the longest one.
class RecoveryRepository extends SyncedStore<SobrietyModel> {
  RecoveryRepository(super.isar, super.cloud, this.events);

  final RecoveryEventRepository events;

  @override
  String get table => 'sobriety';

  @override
  IsarCollection<SobrietyModel> get rows => isar.sobrietyModels;

  /// One row for each person.
  @override
  String? fixedUid(SobrietyModel record) => namedUid('sobriety');

  static int streakOn(DateTime now, DateTime start) => daysBetween(start, now).clamp(0, 100000);

  Future<SobrietyModel> getOrCreate() => inOrder(_getOrCreate);

  Future<SobrietyModel> _getOrCreate() async {
    final now = DateTime.now();
    var status = (await all()).firstOrNull;
    if (status == null) {
      status = SobrietyModel()
        ..sobrietyStartDate = now
        ..currentStreakDays = 0
        ..longestStreakDays = 0
        ..relapseDates = [];
      await save(status);
    }
    await _move(status);
    return _refreshed(status, now);
  }

  SobrietyModel _refreshed(SobrietyModel status, DateTime now) {
    final days = streakOn(now, status.sobrietyStartDate);
    status.currentStreakDays = days;
    if (days > status.longestStreakDays) status.longestStreakDays = days;
    return status;
  }

  Stream<SobrietyModel?> watchSobriety() => watch().map((list) {
    final status = list.firstOrNull;
    return status == null ? null : _refreshed(status, DateTime.now());
  });

  Future<void> logRelapse(RecoveryEventModel event) => inOrder(() async {
    final status = await _getOrCreate();
    status
      ..relapseDates = [...?status.relapseDates, event.time]
      ..sobrietyStartDate = event.time
      ..currentStreakDays = 0;
    await save(status);
    await events.save(event..isRelapse = true);
  });

  Future<void> logUrge(RecoveryEventModel event) => events.save(event..isRelapse = false);

  /// For somebody whose streak began before the app was installed.
  Future<void> setStart(DateTime start) => inOrder(() async {
    final status = await _getOrCreate();
    status.sobrietyStartDate = start;
    await save(_refreshed(status, DateTime.now()));
  });

  /// Versions before 1.1 kept the journal as lines of text. It is moved once.
  Future<void> _move(SobrietyModel status) async {
    final lines = status.triggersLog;
    if (lines == null || lines.isEmpty) return;
    final relapses = [...?status.relapseDates];
    var relapse = 0;
    for (final line in lines) {
      await events.save(parseOldLine(line, line.startsWith('Relapse') ? relapses.elementAtOrNull(relapse++) : null));
    }
    status.triggersLog = [];
    await save(status);
  }

  static RecoveryEventModel parseOldLine(String line, DateTime? relapseTime) {
    if (line.startsWith('Relapse trigger: ')) {
      final text = line.substring('Relapse trigger: '.length).trim();
      String? field(String name) => RegExp('^$name: (.*)\$', multiLine: true).firstMatch(text)?.group(1)?.trim();
      return RecoveryEventModel()
        ..isRelapse = true
        ..time = relapseTime ?? DateTime.now()
        ..trigger = field('Trigger') ?? text
        ..intensity = int.tryParse((field('Urge Intensity') ?? '').split('/').first)
        ..feeling = field('Emotional State')
        ..note = field('Notes') == 'N/A' ? null : field('Notes')
        ..plan = field('Action Plan for Next Time');
    }
    final match = RegExp(r'^Urge triggered by: (.*) at (\S+)$', dotAll: true).firstMatch(line);
    return RecoveryEventModel()
      ..isRelapse = false
      ..time = DateTime.tryParse(match?.group(2) ?? '') ?? DateTime.now()
      ..trigger = match?.group(1) ?? line;
  }

  @override
  Map<String, dynamic> toCloud(SobrietyModel r) => {
    'sobriety_start_date': r.sobrietyStartDate.toUtc().toIso8601String(),
    'current_streak_days': r.currentStreakDays,
    'longest_streak_days': r.longestStreakDays,
    'relapse_dates': [for (final d in r.relapseDates ?? const <DateTime>[]) d.toUtc().toIso8601String()],
    'triggers_log': r.triggersLog ?? const <String>[],
  };

  @override
  SobrietyModel fromCloud(Map<String, dynamic> d, SobrietyModel? r) => (r ?? SobrietyModel())
    ..sobrietyStartDate = (DateTime.tryParse('${d['sobriety_start_date']}') ?? DateTime.now()).toLocal()
    ..currentStreakDays = (d['current_streak_days'] as num?)?.toInt() ?? 0
    ..longestStreakDays = (d['longest_streak_days'] as num?)?.toInt() ?? 0
    ..relapseDates = [
      for (final value in d['relapse_dates'] as List? ?? const [])
        if (DateTime.tryParse('$value') case final time?) time.toLocal(),
    ]
    ..triggersLog = [for (final value in d['triggers_log'] as List? ?? const []) '$value'];
}

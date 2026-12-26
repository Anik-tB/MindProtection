import 'package:isar/isar.dart';

import '../../../../core/sync/synced_store.dart';
import '../models/focus_session_model.dart';

class FocusRepository extends SyncedStore<FocusSessionModel> {
  FocusRepository(super.isar, super.cloud);

  @override
  String get table => 'focus_sessions';

  @override
  IsarCollection<FocusSessionModel> get rows => isar.focusSessionModels;

  /// Newest first.
  Stream<List<FocusSessionModel>> watchFocusSessions() =>
      watch().map((list) => list..sort((a, b) => b.startTime.compareTo(a.startTime)));

  @override
  bool isSame(FocusSessionModel local, FocusSessionModel remote) =>
      local.startTime.isAtSameMomentAs(remote.startTime) && local.subject == remote.subject;

  @override
  Map<String, dynamic> toCloud(FocusSessionModel r) => {
        'subject': r.subject,
        'start_time': r.startTime.toUtc().toIso8601String(),
        'duration_minutes': r.durationMinutes,
        'is_deep_focus': r.isDeepFocus,
        'is_completed': r.isCompleted,
      };

  @override
  FocusSessionModel fromCloud(Map<String, dynamic> d, FocusSessionModel? r) => (r ?? FocusSessionModel())
    ..subject = d['subject'] as String? ?? 'General'
    ..startTime = DateTime.parse(d['start_time'] as String).toLocal()
    ..durationMinutes = (d['duration_minutes'] as num?)?.toInt() ?? 0
    ..isDeepFocus = d['is_deep_focus'] == true
    ..isCompleted = d['is_completed'] == true;
}

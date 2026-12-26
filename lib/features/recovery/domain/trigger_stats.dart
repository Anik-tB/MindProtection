import '../data/models/recovery_event_model.dart';

/// Patterns in the journal: what causes urges, and when they come.
class TriggerStats {
  TriggerStats(this.events);

  final List<RecoveryEventModel> events;

  int get urges => events.where((e) => !e.isRelapse).length;
  int get relapses => events.where((e) => e.isRelapse).length;

  /// The part of all moments that did not end in a relapse, or null without any.
  double? get resisted => events.isEmpty ? null : urges / events.length;

  /// Triggers with how often they were named, most often first.
  List<({String name, int count})> get byTrigger {
    final counts = <String, ({String name, int count})>{};
    for (final event in events) {
      final name = event.trigger.trim();
      if (name.isEmpty) continue;
      final before = counts[name.toLowerCase()];
      counts[name.toLowerCase()] = (name: before?.name ?? name, count: (before?.count ?? 0) + 1);
    }
    return counts.values.toList()..sort((a, b) => b.count != a.count ? b.count - a.count : a.name.compareTo(b.name));
  }

  /// Named at least twice: a single moment is no pattern.
  String? get topTrigger {
    final first = byTrigger.firstOrNull;
    return first == null || first.count < 2 ? null : first.name;
  }

  /// The three hours of the day with the most moments, from five moments on.
  ({int from, int to, int count})? get riskyHours {
    if (events.length < 5) return null;
    var best = 0, bestCount = 0;
    for (var hour = 0; hour < 24; hour++) {
      final count = events.where((e) => (e.time.hour - hour + 24) % 24 < 3).length;
      if (count > bestCount) {
        best = hour;
        bestCount = count;
      }
    }
    return bestCount < 3 ? null : (from: best, to: (best + 3) % 24, count: bestCount);
  }
}

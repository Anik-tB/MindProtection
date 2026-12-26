import 'dart:convert';

/// A time window in which apps stay closed. Days are 1 (Monday) to 7 (Sunday).
/// A window that ends before it starts runs past midnight.
class BlockSchedule {
  const BlockSchedule({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.days,
    required this.packages,
    this.enabled = true,
  });

  final String id;
  final String title;

  /// Minutes after midnight.
  final int start;
  final int end;
  final Set<int> days;
  final Set<String> packages;
  final bool enabled;

  BlockSchedule copyWith({bool? enabled}) => BlockSchedule(
        id: id,
        title: title,
        start: start,
        end: end,
        days: days,
        packages: packages,
        enabled: enabled ?? this.enabled,
      );

  bool isRunning(DateTime now) {
    if (!enabled || start == end) return false;
    final minute = now.hour * 60 + now.minute;
    if (start < end) return days.contains(now.weekday) && minute >= start && minute < end;
    final yesterday = now.weekday == 1 ? 7 : now.weekday - 1;
    return days.contains(now.weekday) && minute >= start || days.contains(yesterday) && minute < end;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'start': start,
        'end': end,
        'days': days.toList()..sort(),
        'packages': packages.toList()..sort(),
        'enabled': enabled,
      };

  factory BlockSchedule.fromJson(Map<String, dynamic> json) => BlockSchedule(
        id: '${json['id']}',
        title: '${json['title']}',
        start: (json['start'] as num?)?.toInt() ?? 0,
        end: (json['end'] as num?)?.toInt() ?? 0,
        days: {for (final d in json['days'] as List? ?? const []) (d as num).toInt()},
        packages: {for (final p in json['packages'] as List? ?? const []) '$p'},
        enabled: json['enabled'] == true,
      );
}

/// What is blocked and when. Android reads the same values, see BlockPolicy.kt.
class BlockPolicy {
  const BlockPolicy({
    this.always = const {},
    this.focusPackages = const {},
    this.focusUntil = 0,
    this.focusTitle = '',
    this.emergencyUntil = 0,
    this.schedules = const [],
    this.limits = const {},
    this.adultFilter = false,
    this.shortsFilter = false,
    this.blockedSites = const {},
  });

  /// Closed at any time.
  final Set<String> always;

  /// Closed during a focus session.
  final Set<String> focusPackages;

  /// Milliseconds since 1970. The times end by themselves, so a block cannot
  /// stay on when the app is closed during a session.
  final int focusUntil;
  final String focusTitle;
  final int emergencyUntil;
  final List<BlockSchedule> schedules;

  /// Minutes a day for an app.
  final Map<String, int> limits;
  final bool adultFilter;
  final bool shortsFilter;
  final Set<String> blockedSites;

  BlockPolicy copyWith({
    Set<String>? always,
    Set<String>? focusPackages,
    int? focusUntil,
    String? focusTitle,
    int? emergencyUntil,
    List<BlockSchedule>? schedules,
    Map<String, int>? limits,
    bool? adultFilter,
    bool? shortsFilter,
    Set<String>? blockedSites,
  }) =>
      BlockPolicy(
        always: always ?? this.always,
        focusPackages: focusPackages ?? this.focusPackages,
        focusUntil: focusUntil ?? this.focusUntil,
        focusTitle: focusTitle ?? this.focusTitle,
        emergencyUntil: emergencyUntil ?? this.emergencyUntil,
        schedules: schedules ?? this.schedules,
        limits: limits ?? this.limits,
        adultFilter: adultFilter ?? this.adultFilter,
        shortsFilter: shortsFilter ?? this.shortsFilter,
        blockedSites: blockedSites ?? this.blockedSites,
      );

  /// True when [next] takes away any protection that this policy gives. Only
  /// such a change asks for the PIN.
  bool isLoosenedBy(BlockPolicy next) {
    if (!next.always.containsAll(always) || !next.focusPackages.containsAll(focusPackages)) return true;
    if (!next.blockedSites.containsAll(blockedSites)) return true;
    if (adultFilter && !next.adultFilter || shortsFilter && !next.shortsFilter) return true;
    for (final entry in limits.entries) {
      final limit = next.limits[entry.key];
      if (limit == null || limit > entry.value) return true;
    }
    final byId = {for (final s in next.schedules) s.id: s};
    for (final old in schedules.where((s) => s.enabled)) {
      final now = byId[old.id];
      if (now == null || jsonEncode(now.toJson()) != jsonEncode(old.toJson())) return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
        'always': always.toList()..sort(),
        'focusPackages': focusPackages.toList()..sort(),
        'focusUntil': focusUntil,
        'focusTitle': focusTitle,
        'emergencyUntil': emergencyUntil,
        'adultFilter': adultFilter,
        'shortsFilter': shortsFilter,
        'blockedSites': blockedSites.toList()..sort(),
        'limits': limits,
        'schedules': [for (final s in schedules) s.toJson()],
      };

  factory BlockPolicy.fromJson(Map<String, dynamic> json) {
    Set<String> strings(String key) => {for (final v in json[key] as List? ?? const []) '$v'};
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    return BlockPolicy(
      always: strings('always'),
      focusPackages: strings('focusPackages'),
      focusUntil: number('focusUntil'),
      focusTitle: '${json['focusTitle'] ?? ''}',
      emergencyUntil: number('emergencyUntil'),
      adultFilter: json['adultFilter'] == true,
      shortsFilter: json['shortsFilter'] == true,
      blockedSites: strings('blockedSites'),
      limits: {
        for (final e in (json['limits'] as Map? ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
      },
      schedules: [
        for (final s in json['schedules'] as List? ?? const [])
          BlockSchedule.fromJson(Map<String, dynamic>.from(s as Map)),
      ],
    );
  }
}

/// "https://www.Example.com/page" becomes "example.com"; null when it is no site.
String? cleanSite(String input) {
  var text = input.trim().toLowerCase();
  if (text.contains('://')) text = text.split('://').last;
  text = text.split(RegExp(r'[/?#:]')).first.replaceFirst(RegExp(r'^(www\.|m\.)'), '');
  return RegExp(r'^([a-z0-9-]+\.)+[a-z]{2,}$').hasMatch(text) ? text : null;
}

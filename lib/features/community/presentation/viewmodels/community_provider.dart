import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/supabase_auth_service.dart';
import '../../../../core/network/supabase_config.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';

class LeaderboardUser {
  const LeaderboardUser({
    required this.userId,
    required this.username,
    required this.avatarUrl,
    required this.level,
    required this.focusMinutes,
  });

  final String userId;
  final String username;
  final String avatarUrl;
  final int level;

  /// Minutes of finished sessions in the last seven days.
  final int focusMinutes;

  factory LeaderboardUser.fromJson(Map<String, dynamic> json) => LeaderboardUser(
        userId: json['id'] as String? ?? '',
        username: json['username'] as String? ?? 'Guardian',
        avatarUrl: json['avatar_url'] as String? ?? '🛡️',
        level: (json['level'] as num?)?.toInt() ?? 1,
        focusMinutes: (json['focus_minutes'] as num?)?.toInt() ?? 0,
      );
}

enum BuddyState { buddy, askedMe, askedByMe }

class Buddy {
  const Buddy({
    required this.id,
    required this.username,
    required this.avatar,
    required this.level,
    required this.state,
    this.minutesToday,
    this.minutesWeek,
    this.studyingUntil,
  });

  final String id;
  final String username;
  final String avatar;
  final int level;
  final BuddyState state;

  /// Only known once both have agreed.
  final int? minutesToday;
  final int? minutesWeek;
  final DateTime? studyingUntil;

  factory Buddy.fromJson(Map<String, dynamic> json) => Buddy(
        id: json['id'] as String,
        username: json['username'] as String? ?? 'Guardian',
        avatar: json['avatar_url'] as String? ?? '🛡️',
        level: (json['level'] as num?)?.toInt() ?? 1,
        state: switch (json['state']) {
          'buddy' => BuddyState.buddy,
          'asked_me' => BuddyState.askedMe,
          _ => BuddyState.askedByMe,
        },
        minutesToday: (json['minutes_today'] as num?)?.toInt(),
        minutesWeek: (json['minutes_week'] as num?)?.toInt(),
        studyingUntil: DateTime.tryParse('${json['studying_until']}')?.toLocal(),
      );
}

class CommunityState {
  const CommunityState({
    this.leaderboard = const [],
    this.buddies = const [],
    this.roomUsers = const [],
    this.roomCounts = const {},
    this.nudges = const [],
    this.roomName,
    this.buddyCode,
    this.isLoading = false,
    this.error,
  });

  final List<LeaderboardUser> leaderboard;
  final List<Buddy> buddies;
  final List<Map<String, dynamic>> roomUsers;
  final Map<String, int> roomCounts;

  /// Names of buddies who sent a sign since the last look.
  final List<String> nudges;
  final String? roomName;
  final String? buddyCode;
  final bool isLoading;
  final String? error;

  CommunityState copyWith({
    List<LeaderboardUser>? leaderboard,
    List<Buddy>? buddies,
    List<Map<String, dynamic>>? roomUsers,
    Map<String, int>? roomCounts,
    List<String>? nudges,
    String? Function()? roomName,
    String? buddyCode,
    bool? isLoading,
    String? Function()? error,
  }) =>
      CommunityState(
        leaderboard: leaderboard ?? this.leaderboard,
        buddies: buddies ?? this.buddies,
        roomUsers: roomUsers ?? this.roomUsers,
        roomCounts: roomCounts ?? this.roomCounts,
        nudges: nudges ?? this.nudges,
        roomName: roomName == null ? this.roomName : roomName(),
        buddyCode: buddyCode ?? this.buddyCode,
        isLoading: isLoading ?? this.isLoading,
        error: error == null ? this.error : error(),
      );
}

/// The questions to the server. The functions are in supabase_schema.sql.
class CommunitySupabaseService {
  CommunitySupabaseService([SupabaseClient? client])
      : _own = client ?? (SupabaseConfig.isReady ? Supabase.instance.client : null);

  final SupabaseClient? _own;
  SupabaseClient get _client => _own!;

  String? get currentUserId => _own?.auth.currentUser?.id;

  Future<List<Map<String, dynamic>>> _rows(String function, [Map<String, dynamic>? params]) async {
    final result = await _client.rpc<List<dynamic>>(function, params: params);
    return [for (final row in result) Map<String, dynamic>.from(row as Map)];
  }

  Future<String?> saveProfile({required String name, required String avatar, required int level, required bool share}) async {
    final row = await _client
        .from('profiles')
        .upsert({
          'id': currentUserId,
          'username': name,
          'avatar_url': avatar,
          'level': level,
          'share_profile': share,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .select('buddy_code')
        .single();
    return row['buddy_code'] as String?;
  }

  Future<List<Map<String, dynamic>>> fetchLeaderboard() => _rows('weekly_leaderboard');
  Future<List<Map<String, dynamic>>> fetchBuddies() => _rows('my_buddies');
  Future<List<Map<String, dynamic>>> fetchRoomUsers(String room) => _rows('study_room', {'room': room});
  Future<List<Map<String, dynamic>>> fetchRoomCounts() => _rows('room_counts');
  Future<List<Map<String, dynamic>>> takeNudges() => _rows('take_nudges');

  Future<String> askBuddy(String code) => _client.rpc<String>('ask_buddy', params: {'code': code});
  Future<void> acceptBuddy(String id) => _client.rpc<void>('accept_buddy', params: {'person': id});
  Future<void> removeBuddy(String id) => _client.rpc<void>('remove_buddy', params: {'person': id});
  Future<bool> sendNudge(String id) => _client.rpc<bool>('send_nudge', params: {'person': id});

  Future<void> joinRoom(String room, int minutes) => _client.from('active_study_sessions').upsert({
        'user_id': currentUserId,
        'room_name': room,
        'joined_at': DateTime.now().toUtc().toIso8601String(),
        'ends_at': DateTime.now().toUtc().add(Duration(minutes: minutes)).toIso8601String(),
      }, onConflict: 'user_id');

  Future<void> leaveRoom() async {
    final me = currentUserId;
    if (me != null) await _client.from('active_study_sessions').delete().eq('user_id', me);
  }
}

final communitySupabaseServiceProvider = Provider<CommunitySupabaseService>((ref) => CommunitySupabaseService());

class CommunityNotifier extends StateNotifier<CommunityState> {
  CommunityNotifier(this._ref) : super(const CommunityState()) {
    refresh();
  }

  final Ref _ref;
  Timer? _poll;
  Timer? _roomEnd;

  CommunitySupabaseService get _service => _ref.read(communitySupabaseServiceProvider);
  bool get isSignedIn => _service.currentUserId != null;

  @override
  void dispose() {
    _poll?.cancel();
    _roomEnd?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    if (!isSignedIn) return;
    // Not in the constructor itself: other providers may still be building.
    await Future<void>.value();
    if (!mounted) return;
    state = state.copyWith(isLoading: true, error: () => null);
    try {
      final settings = _ref.read(appSettingsProvider);
      final code = await _service.saveProfile(
        name: settings.name,
        avatar: settings.avatar,
        level: _ref.read(gamificationProvider).level,
        share: settings.shareOnLeaderboard,
      );
      final (board, buddies, counts, nudges) = await (
        _service.fetchLeaderboard(),
        _service.fetchBuddies(),
        _service.fetchRoomCounts(),
        _service.takeNudges(),
      ).wait;
      if (!mounted) return;
      state = state.copyWith(
        leaderboard: board.map(LeaderboardUser.fromJson).toList(),
        buddies: buddies.map(Buddy.fromJson).toList(),
        roomCounts: {for (final row in counts) '${row['room_name']}': (row['people'] as num).toInt()},
        nudges: [for (final row in nudges) '${row['username']}', ...state.nudges],
        buddyCode: code,
        isLoading: false,
      );
    } catch (e) {
      debugPrint('Community could not be loaded: $e');
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: () => 'The community could not be reached. Check your connection.');
    }
  }

  void clearNudges() => state = state.copyWith(nudges: const []);

  Future<bool> joinStudyRoom(String room, int minutes) async {
    if (!isSignedIn) return false;
    try {
      await _service.joinRoom(room, minutes);
    } catch (e) {
      debugPrint('Joining the room failed: $e');
      return false;
    }
    if (!mounted) return false;
    state = state.copyWith(roomName: () => room, roomUsers: const []);
    _poll?.cancel();
    _roomEnd?.cancel();
    await _loadRoom(room);
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => _loadRoom(room));
    _roomEnd = Timer(Duration(minutes: minutes), leaveStudyRoom);
    return true;
  }

  Future<void> leaveStudyRoom() async {
    _poll?.cancel();
    _roomEnd?.cancel();
    if (mounted) state = state.copyWith(roomName: () => null, roomUsers: const []);
    try {
      await _service.leaveRoom();
    } catch (e) {
      // The server lets the place go at the end of the time anyway.
      debugPrint('Leaving the room failed: $e');
    }
  }

  Future<void> _loadRoom(String room) async {
    try {
      final users = await _service.fetchRoomUsers(room);
      if (mounted && state.roomName == room) state = state.copyWith(roomUsers: users);
    } catch (e) {
      debugPrint('The room could not be loaded: $e');
    }
  }

  /// Returns what to tell the person.
  Future<String> askBuddy(String code) async {
    try {
      final answer = await _service.askBuddy(code);
      await refresh();
      return switch (answer) {
        'asked' => 'Request sent. You are buddies once the other person agrees.',
        'accepted' => 'You are buddies now.',
        'too_many' => 'You have sent too many requests.',
        _ => 'Nobody has this code.',
      };
    } catch (e) {
      debugPrint('Asking failed: $e');
      return 'This did not work. Check your connection.';
    }
  }

  Future<void> acceptBuddy(String id) => _then(_service.acceptBuddy(id));
  Future<void> removeBuddy(String id) => _then(_service.removeBuddy(id));

  Future<void> _then(Future<void> action) async {
    try {
      await action;
    } catch (e) {
      debugPrint('The change was not saved: $e');
    }
    await refresh();
  }

  /// False when it was not sent, for example because the last one was less than an hour ago.
  Future<bool> sendNudge(String id) async {
    try {
      return await _service.sendNudge(id);
    } catch (e) {
      debugPrint('The sign was not sent: $e');
      return false;
    }
  }
}

final communityProvider = StateNotifierProvider<CommunityNotifier, CommunityState>((ref) {
  // Another person signs in: nothing of the old one may stay.
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return CommunityNotifier(ref);
});

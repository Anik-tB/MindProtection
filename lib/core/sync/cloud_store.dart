import 'package:supabase_flutter/supabase_flutter.dart';

/// The few things that sync needs from the server.
abstract interface class CloudStore {
  String? get userId;

  /// Rows of the signed-in person that reached the server after [since], oldest first.
  Future<List<Map<String, dynamic>>> fetch(String table, {String? since});

  Future<void> upsert(String table, List<Map<String, dynamic>> rows);
}

class SupabaseCloudStore implements CloudStore {
  SupabaseCloudStore(this._client);

  final SupabaseClient _client;

  /// The server gives at most 1000 rows for one question.
  static const _page = 500;

  @override
  String? get userId => _client.auth.currentUser?.id;

  @override
  Future<List<Map<String, dynamic>>> fetch(String table, {String? since}) async {
    final user = userId;
    if (user == null) return [];
    final rows = <Map<String, dynamic>>[];
    while (true) {
      var query = _client.from(table).select().eq('user_id', user);
      if (since != null) query = query.gte('synced_at', since);
      final part = await query
          .order('synced_at', ascending: true)
          .order('uid', ascending: true)
          .range(rows.length, rows.length + _page - 1);
      rows.addAll(part);
      if (part.length < _page) return rows;
    }
  }

  @override
  Future<void> upsert(String table, List<Map<String, dynamic>> rows) async {
    final user = userId;
    if (user == null) return;
    for (var start = 0; start < rows.length; start += 200) {
      final part = rows.skip(start).take(200).map((row) => {...row, 'user_id': user});
      await _client.from(table).upsert(part.toList(), onConflict: 'user_id,uid');
    }
  }
}

/// Used without an account, and when the server was not set up.
class NoCloudStore implements CloudStore {
  const NoCloudStore();

  @override
  String? get userId => null;

  @override
  Future<List<Map<String, dynamic>>> fetch(String table, {String? since}) async => [];

  @override
  Future<void> upsert(String table, List<Map<String, dynamic>> rows) async {}
}

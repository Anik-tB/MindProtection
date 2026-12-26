import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'cloud_store.dart';
import 'synced_record.dart';

/// Reads and writes one kind of record on this phone and keeps the cloud equal.
///
/// Every change is saved here first, so the app works without a network. When
/// the same row was changed on two phones, the later change wins.
abstract class SyncedStore<T extends SyncedRecord> {
  SyncedStore(this.isar, this.cloud);

  final Isar isar;
  final CloudStore cloud;

  /// The name of the table on the server.
  String get table;

  IsarCollection<T> get rows;

  Map<String, dynamic> toCloud(T record);

  /// Writes the values of [data] into [record], or into a new one.
  T fromCloud(Map<String, dynamic> data, T? record);

  /// A fixed uid for records of which only one may exist, such as one per day.
  String? fixedUid(T record) => null;

  /// For rows of older versions, which had no uid: true when both are the same thing.
  bool isSame(T local, T remote) => false;

  static const _uuid = Uuid();
  Future<void>? _running;

  Future<List<T>> all() async {
    final list = await rows.where().findAll();
    return list.where((record) => !record.isDeleted).toList();
  }

  Stream<List<T>> watch() => rows
      .where()
      .watch(fireImmediately: true)
      .map((list) => list.where((record) => !record.isDeleted).toList());

  Future<T?> find(int id) async {
    final record = await rows.get(id);
    return record == null || record.isDeleted ? null : record;
  }

  Future<T?> findUid(String uid) async {
    final list = await rows.where().findAll();
    return list.where((record) => record.uid == uid).firstOrNull;
  }

  Future<void> save(T record) async {
    _stamp(record);
    await isar.writeTxn(() => rows.put(record));
    _syncSoon();
  }

  Future<void> remove(int id) async {
    final record = await rows.get(id);
    if (record == null) return;
    record.isDeleted = true;
    await save(record);
  }

  Future<void> _last = Future.value();

  /// Runs changes that first read a row one after the other. Otherwise two quick
  /// taps would both start from the same old value. Do not call it inside itself.
  Future<R> inOrder<R>(Future<R> Function() change) {
    final result = _last.then((_) => change());
    _last = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  void _stamp(T record) {
    record
      ..uid = fixedUid(record) ?? record.uid ?? _uuid.v4()
      ..updatedAt = DateTime.now().toUtc()
      ..needsSync = true;
  }

  void _syncSoon() {
    if (cloud.userId == null) return;
    // A failure is not lost: the row keeps its mark and goes with the next sync.
    unawaited(sync().catchError((Object e) => debugPrint('Sync of $table waits: $e')));
  }

  /// Fetches and sends changes. Throws when the server cannot be reached.
  Future<void> sync() async {
    // While one sync runs, a second caller waits and then runs its own, so that
    // a change made in the meantime is not left behind.
    while (_running != null) {
      try {
        await _running;
      } catch (_) {}
    }
    final run = _sync();
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
  }

  Map<String, dynamic> _withMarks(T record) => {
        ...toCloud(record),
        'uid': record.uid,
        'updated_at': record.updatedAt!.toUtc().toIso8601String(),
        'is_deleted': record.isDeleted,
      };

  /// All rows in the form of the cloud, for a backup.
  Future<List<Map<String, dynamic>>> exportRows() async {
    await _giveOldRowsUids();
    return [for (final record in await all()) _withMarks(record)];
  }

  /// Puts the rows of a backup back. A row that was changed later stays as it is.
  /// Returns how many rows were new or changed.
  Future<int> importRows(List<Map<String, dynamic>> backup) async {
    await _giveOldRowsUids();
    var count = 0;
    await isar.writeTxn(() async {
      final local = {for (final record in await rows.where().findAll()) record.uid: record};
      for (final data in backup) {
        if (!await _take(data, local)) continue;
        count++;
        final record = local[data['uid']];
        if (record != null) await rows.put(record..needsSync = true);
      }
    });
    _syncSoon();
    return count;
  }

  /// How many rows the cloud does not know yet.
  Future<int> waiting() async =>
      (await rows.where().findAll()).where((record) => record.needsSync || record.uid == null).length;

  String _cursorKey(String user) => 'sync_cursor_${user}_$table';

  Future<void> _sync() async {
    final user = cloud.userId;
    if (user == null) return;
    await _giveOldRowsUids();

    final prefs = await SharedPreferences.getInstance();
    final key = _cursorKey(user);
    final incoming = await cloud.fetch(table, since: prefs.getString(key));
    await isar.writeTxn(() async {
      final local = {
        for (final record in await rows.where().findAll()) record.uid: record,
      };
      for (final data in incoming) {
        await _take(data, local);
      }
    });
    final last = incoming.isEmpty ? null : incoming.last['synced_at'];
    if (last is String) await prefs.setString(key, last);

    final waiting = (await rows.where().findAll()).where((record) => record.needsSync).toList();
    if (waiting.isEmpty) return;
    await cloud.upsert(table, [
      for (final record in waiting) _withMarks(record),
    ]);
    await isar.writeTxn(() async {
      for (final sent in waiting) {
        final now = await rows.get(sent.id);
        // Changed again while it was on its way: it has to be sent once more.
        if (now == null || now.updatedAt != sent.updatedAt) continue;
        if (now.isDeleted) {
          await rows.delete(now.id);
        } else {
          await rows.put(now..needsSync = false);
        }
      }
    });
  }

  /// Takes one row from outside. Returns true when it changed something.
  Future<bool> _take(Map<String, dynamic> data, Map<String?, T> local) async {
    final uid = data['uid'] as String?;
    if (uid == null) return false;
    final changed = DateTime.tryParse('${data['updated_at']}')?.toUtc() ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final deleted = data['is_deleted'] == true;
    final mine = local[uid];
    if (mine == null && !deleted) {
      final remote = fromCloud(data, null);
      final twin = local.values.where((r) => r.needsSync && !r.isDeleted && isSame(r, remote)).firstOrNull;
      if (twin != null) {
        // The same row, sent by an older version. What this phone has is newer.
        local.remove(twin.uid);
        twin.uid = uid;
        await rows.put(twin);
        local[uid] = twin;
        return false;
      }
    }
    if (mine?.updatedAt != null && !changed.isAfter(mine!.updatedAt!.toUtc())) return false;
    if (deleted) {
      if (mine == null) return false;
      await rows.delete(mine.id);
      local.remove(uid);
      return true;
    }
    final record = fromCloud(data, mine)
      ..uid = uid
      ..updatedAt = changed
      ..isDeleted = false
      ..needsSync = false;
    await rows.put(record);
    local[uid] = record;
    return true;
  }

  /// Rows that were written before version 1.1 have no uid yet.
  Future<void> _giveOldRowsUids() async {
    final old = (await rows.where().findAll()).where((record) => record.uid == null).toList();
    if (old.isEmpty) return;
    await isar.writeTxn(() async {
      for (final record in old) {
        record
          ..uid = fixedUid(record) ?? _uuid.v4()
          ..updatedAt = DateTime.now().toUtc()
          ..needsSync = true;
        await rows.put(record);
      }
    });
  }
}

/// A uid that is the same on every phone for the same [name], such as a date.
String namedUid(String name) => const Uuid().v5(Namespace.url.value, 'mindprotection:$name');

/// "2026-12-27", from the calendar of the phone.
String dayKey(DateTime time) =>
    '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}';

DateTime dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

/// Whole calendar days between two moments. It does not depend on the hour or on
/// days with 23 or 25 hours.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(to.year, to.month, to.day)
    .difference(DateTime.utc(from.year, from.month, from.day))
    .inDays;

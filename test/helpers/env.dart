import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isar/isar.dart';
import 'package:mind_protection/core/data_providers.dart';
import 'package:mind_protection/core/db/isar_service.dart';
import 'package:mind_protection/core/settings/app_settings.dart';
import 'package:mind_protection/core/sync/cloud_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A server in memory, with the same rules as supabase_schema.sql: one row for
/// each uid, and every write gets the time at which it arrived.
class FakeCloud {
  final tables = <String, Map<String, Map<String, dynamic>>>{};
  bool isDown = false;
  int _arrived = 0;

  CloudStore as(String user) => _FakeCloudStore(this, user);
}

class _FakeCloudStore implements CloudStore {
  _FakeCloudStore(this.cloud, this.userId);
  final FakeCloud cloud;

  @override
  final String userId;

  @override
  Future<List<Map<String, dynamic>>> fetch(String table, {String? since}) async {
    if (cloud.isDown) throw const SocketException('no network');
    return (cloud.tables[table] ?? const {})
        .values
        .where((r) => r['user_id'] == userId && (since == null || (r['synced_at'] as String).compareTo(since) >= 0))
        .map((r) => {...r})
        .toList()
      ..sort((a, b) => (a['synced_at'] as String).compareTo(b['synced_at'] as String));
  }

  @override
  Future<void> upsert(String table, List<Map<String, dynamic>> rows) async {
    if (cloud.isDown) throw const SocketException('no network');
    for (final row in rows) {
      final arrived = DateTime.utc(2026).add(Duration(milliseconds: ++cloud._arrived)).toIso8601String();
      (cloud.tables[table] ??= {})['$userId/${row['uid']}'] = {...row, 'user_id': userId, 'synced_at': arrived};
    }
  }
}

String _library() {
  final cache = Platform.environment['PUB_CACHE'] ?? '${Platform.environment['HOME']}/.pub-cache';
  return '$cache/hosted/pub.dev/isar_flutter_libs-3.1.0+1/linux/libisar.so';
}

Future<Isar> openTestIsar() async {
  await Isar.initializeIsarCore(libraries: {Abi.linuxX64: _library()});
  final directory = await Directory.systemTemp.createTemp('mp_test');
  final isar = await IsarService.open(directory.path, name: directory.path.split('/').last);
  addTearDown(() async {
    if (isar.isOpen) await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) await directory.delete(recursive: true);
  });
  return isar;
}

/// One phone: its own database, the given server and an own clock.
Future<ProviderContainer> phone({
  CloudStore cloud = const NoCloudStore(),
  Map<String, Object>? prefs,
  DateTime Function()? now,
  List<Override> overrides = const [],
  Isar? isar,
}) async {
  if (prefs != null) SharedPreferences.setMockInitialValues(prefs);
  final container = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
    isarProvider.overrideWithValue(isar ?? await openTestIsar()),
    cloudStoreProvider.overrideWithValue(cloud),
    if (now != null) clockProvider.overrideWithValue(now),
    ...overrides,
  ]);
  if (isar == null) addTearDown(container.dispose);
  return container;
}

/// Loads the real fonts, so that sizes and pictures are as on a phone.
Future<void> loadFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  // The app asks for a font when it is first used; here all of them are there before.
  for (final weight in const [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700, FontWeight.w800, FontWeight.w900]) {
    GoogleFonts.inter(fontWeight: weight);
    GoogleFonts.outfit(fontWeight: weight);
  }
  await GoogleFonts.pendingFonts();
  // .../cache/artifacts/engine/linux-x64/flutter_tester
  final artifacts = File(Platform.resolvedExecutable).parent.parent.parent.path;
  final icons = File('$artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync();
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.buffer)))).load();
}

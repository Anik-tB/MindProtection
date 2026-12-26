import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'network/supabase_config.dart';
import 'sync/cloud_store.dart';

/// Opened in main(), and in tests in a folder of their own.
final isarProvider = Provider<Isar>((ref) => throw StateError('isarProvider has to be set at the start'));

final cloudStoreProvider = Provider<CloudStore>(
  (ref) => SupabaseConfig.isReady ? SupabaseCloudStore(Supabase.instance.client) : const NoCloudStore(),
);

/// The time now. Tests put a fixed one here.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

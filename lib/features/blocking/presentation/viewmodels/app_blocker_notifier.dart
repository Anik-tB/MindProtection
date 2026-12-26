import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../data/models/block_policy.dart';
import '../../data/services/android_blocking_service.dart';

/// Popular apps that can be chosen quickly.
const kPopularBlockableApps = [
  (name: 'Instagram', pkg: 'com.instagram.android'),
  (name: 'TikTok', pkg: 'com.zhiliaoapp.musically'),
  (name: 'YouTube', pkg: 'com.google.android.youtube'),
  (name: 'Twitter / X', pkg: 'com.twitter.android'),
  (name: 'Facebook', pkg: 'com.facebook.katana'),
  (name: 'Snapchat', pkg: 'com.snapchat.android'),
  (name: 'Reddit', pkg: 'com.reddit.frontpage'),
  (name: 'WhatsApp', pkg: 'com.whatsapp'),
  (name: 'Discord', pkg: 'com.discord'),
  (name: 'Pinterest', pkg: 'com.pinterest'),
  (name: 'LinkedIn', pkg: 'com.linkedin.android'),
  (name: 'Messenger', pkg: 'com.facebook.orca'),
];

const kDefaultFocusApps = {
  'com.instagram.android',
  'com.zhiliaoapp.musically',
  'com.google.android.youtube',
  'com.twitter.android',
  'com.facebook.katana',
  'com.snapchat.android',
  'com.reddit.frontpage',
};

/// Apps with an icon on this phone. Empty when it is not an Android phone.
final installedAppsProvider = FutureProvider<List<({String name, String pkg})>>((ref) async => [
      for (final app in await AndroidBlockingService.getInstalledApps())
        (name: '${app['appName']}', pkg: '${app['packageName']}'),
    ]);

/// What is blocked. The policy is read before the first page is drawn and every
/// change goes to Android at once, so the switches always show what really holds.
class BlockPolicyNotifier extends StateNotifier<BlockPolicy> {
  BlockPolicyNotifier(super.start, this._save);

  final Future<void> Function(BlockPolicy policy) _save;

  Future<void> change(BlockPolicy Function(BlockPolicy policy) change) async {
    state = change(state);
    await _save(state);
  }

  Future<void> startFocus(DateTime until, String title) => change((p) => p.copyWith(
        focusUntil: until.millisecondsSinceEpoch,
        focusTitle: title,
        focusPackages: p.focusPackages.isEmpty ? kDefaultFocusApps : p.focusPackages,
      ));

  Future<void> endFocus() => change((p) => p.copyWith(focusUntil: 0));
}

const _policyKey = 'block_policy';

/// Reads the policy that holds on the phone. Elsewhere the last saved one is used.
Future<BlockPolicy> loadBlockPolicy(String? saved) async {
  final native = await AndroidBlockingService.getPolicy();
  if (native != null) return native;
  if (saved == null) return const BlockPolicy();
  try {
    return BlockPolicy.fromJson(jsonDecode(saved) as Map<String, dynamic>);
  } on FormatException {
    return const BlockPolicy();
  }
}

/// Set in main() with the policy from [loadBlockPolicy].
final initialBlockPolicyProvider = Provider<BlockPolicy>((ref) => const BlockPolicy());

final blockPolicyProvider = StateNotifierProvider<BlockPolicyNotifier, BlockPolicy>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BlockPolicyNotifier(ref.watch(initialBlockPolicyProvider), (policy) async {
    await prefs.setString(_policyKey, jsonEncode(policy.toJson()));
    await AndroidBlockingService.setPolicy(policy);
  });
});

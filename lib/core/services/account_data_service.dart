import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data_providers.dart';
import '../network/cloud_sync_notifier.dart';
import '../network/supabase_auth_service.dart';
import '../settings/app_settings.dart';
import '../../features/blocking/presentation/viewmodels/app_blocker_notifier.dart';
import '../../features/blocking/data/models/block_policy.dart';
import '../../features/notifications/data/services/notification_service.dart';
import '../../features/security/presentation/viewmodels/pin_security_provider.dart';

/// Keeps the data on this phone and the signed-in person together.
///
/// Rows on the phone belong to one account. Without this, the next person who
/// signs in would see them and sync them into their own account.
class AccountDataService {
  AccountDataService(this._ref);

  final Ref _ref;
  static const _ownerKey = 'data_owner';

  /// To be called whenever somebody is signed in, before anything is shown.
  Future<void> signedIn(String user) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    final owner = prefs.getString(_ownerKey);
    if (owner != null && owner != user) await _clearRows();
    // Rows that were made without an account are taken along into the new one.
    if (owner != user) await prefs.setString(_ownerKey, user);
  }

  Future<void> _clearRows() async {
    final isar = _ref.read(isarProvider);
    await isar.writeTxn(isar.clear);
    final prefs = _ref.read(sharedPreferencesProvider);
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('sync_cursor_') || key == 'ai_coach_chat_history' || key == 'last_synced_at') {
        await prefs.remove(key);
      }
    }
  }

  /// Signs out and leaves nothing of the account on this phone.
  Future<void> signOut() async {
    await _ref.read(authServiceProvider).signOut();
    await _clearRows();
    await _ref.read(sharedPreferencesProvider).remove(_ownerKey);
    _refresh();
  }

  /// Deletes the account and its rows on the server, then everything here.
  Future<void> deleteAccount() async {
    await _ref.read(authServiceProvider).deleteAccount();
    await signOut();
  }

  /// Back to the state after the installation. The blocker is switched off too.
  Future<void> resetEverything() async {
    final prefs = _ref.read(sharedPreferencesProvider);
    if (_ref.read(authServiceProvider).currentUser != null) await _ref.read(authServiceProvider).signOut();
    await _ref.read(blockPolicyProvider.notifier).change((_) => const BlockPolicy());
    await NotificationService.clearVaultNotifications();
    await _clearRows();
    await _ref.read(pinSecurityProvider.notifier).clearPin();
    await prefs.clear();
    _refresh();
  }

  void _refresh() {
    _ref
      ..invalidate(cloudSyncNotifierProvider)
      ..invalidate(appSettingsProvider);
  }
}

final accountDataServiceProvider = Provider<AccountDataService>(AccountDataService.new);

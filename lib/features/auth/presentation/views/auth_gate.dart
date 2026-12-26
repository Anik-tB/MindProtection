import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/cloud_sync_notifier.dart';
import '../../../../core/network/supabase_auth_service.dart';
import '../../../../core/services/account_data_service.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../dashboard/presentation/views/main_navigation_shell.dart';
import 'login_view.dart';

/// Makes the rows on this phone belong to the signed-in person, then loads the
/// newest ones. The app is shown before the network has answered.
final accountReadyProvider = FutureProvider.family<void, String>((ref, user) async {
  await ref.read(accountDataServiceProvider).signedIn(user);
  ref.read(cloudSyncNotifierProvider.notifier).syncAllRepositories().ignore();
});

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authStateProvider);
    final auth = ref.watch(authServiceProvider);
    final user = auth.hasSession ? auth.currentUser : null;
    if (user == null) {
      return !auth.isAvailable || ref.watch(appSettingsProvider.select((s) => s.guestMode))
          ? const MainNavigationShell()
          : const LoginView();
    }
    return ref.watch(accountReadyProvider(user.id)).when(
          data: (_) => const MainNavigationShell(),
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (error, _) => Scaffold(
            body: Center(
              child: Padding(padding: const EdgeInsets.all(24), child: Text('The data on this phone could not be opened: $error')),
            ),
          ),
        );
  }
}

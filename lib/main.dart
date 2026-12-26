import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/data_providers.dart';
import 'core/db/isar_service.dart';
import 'core/network/supabase_config.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/views/auth_gate.dart';
import 'features/blocking/data/services/android_blocking_service.dart';
import 'features/blocking/presentation/viewmodels/app_blocker_notifier.dart';
import 'features/security/presentation/viewmodels/pin_security_provider.dart';
import 'features/security/presentation/views/pin_verification_screen.dart';
import 'features/theme/presentation/viewmodels/theme_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The fonts are part of the app. Nothing is loaded from Google.
  GoogleFonts.config.allowRuntimeFetching = false;

  final (prefs, directory) = await (SharedPreferences.getInstance(), getApplicationDocumentsDirectory()).wait;
  final isar = await IsarService.open(directory.path);
  final policy = await loadBlockPolicy(prefs.getString('block_policy'));

  // The app also works without a server.
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(url: SupabaseConfig.url, publishableKey: SupabaseConfig.publishableKey);
      SupabaseConfig.isReady = true;
    } on Object catch (e) {
      debugPrint('Started without a server: $e');
    }
  }
  if (prefs.getBool('private_screen') ?? false) await AndroidBlockingService.setPrivateScreen(true);

  runApp(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      isarProvider.overrideWithValue(isar),
      initialBlockPolicyProvider.overrideWithValue(policy),
    ],
    child: const MindProtectionApp(),
  ));
}

class MindProtectionApp extends ConsumerWidget {
  const MindProtectionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(themeProvider);
    return MaterialApp(
      title: 'MindProtection',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      builder: (context, child) => _AppLock(child: child!),
      home: const AuthGate(),
    );
  }
}

/// Covers the whole app, with every open page and dialog, until the PIN is
/// entered: at the start, and again after more than a minute in the background.
class _AppLock extends ConsumerStatefulWidget {
  const _AppLock({required this.child});
  final Widget child;

  @override
  ConsumerState<_AppLock> createState() => _AppLockState();
}

class _AppLockState extends ConsumerState<_AppLock> with WidgetsBindingObserver {
  static const _grace = Duration(minutes: 1);

  late bool _locked = _isWanted;
  DateTime? _left;

  bool get _isWanted {
    final pin = ref.read(pinSecurityProvider);
    return pin.hasPin && pin.isStartupLockEnabled;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _left ??= DateTime.now();
    if (state != AppLifecycleState.resumed) return;
    final left = _left;
    _left = null;
    // A clock that was set back counts as a long time, too.
    if (left == null || !_isWanted) return;
    final away = DateTime.now().difference(left);
    if (away > _grace || away.isNegative) setState(() => _locked = true);
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        // Kept, so that nothing that was being written is lost.
        ExcludeSemantics(
          excluding: _locked,
          child: ExcludeFocus(excluding: _locked, child: Offstage(offstage: _locked, child: widget.child)),
        ),
        if (_locked)
          // A navigator of its own, for the dialog about a forgotten PIN.
          HeroControllerScope.none(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => PinVerificationScreen(
                  title: 'Unlock MindProtection',
                  onVerified: () => setState(() => _locked = false),
                ),
              ),
            ),
          ),
      ]);
}

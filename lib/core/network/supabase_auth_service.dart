import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'supabase_config.dart';

class SupabaseAuthService {
  SupabaseAuthService({SupabaseClient? client})
      : _own = client ?? (SupabaseConfig.isReady ? Supabase.instance.client : null);

  final SupabaseClient? _own;

  /// False when the app was started without a server.
  bool get isAvailable => _own != null;

  SupabaseClient get _client => _own ?? (throw const AuthException('Accounts are not available right now.'));

  // Get current user session
  User? get currentUser => _own?.auth.currentUser;

  // Stream of auth state changes
  Stream<AuthState> get authStateChanges => _own?.auth.onAuthStateChange ?? const Stream.empty();

  // Check if session exists synchronously
  bool get hasSession => _own?.auth.currentSession != null;

  // Sign up with email & password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: username != null ? {'username': username} : null,
    );
  }

  // Sign in with email & password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Sends a code by email, with which a new password can be set.
  Future<void> sendResetCode(String email) => _client.auth.resetPasswordForEmail(email);

  Future<void> setNewPassword({required String email, required String code, required String password}) async {
    await _client.auth.verifyOTP(email: email, token: code, type: OtpType.recovery);
    await _client.auth.updateUser(UserAttributes(password: password));
  }

  /// Asks for the password again before something that cannot be undone.
  Future<bool> checkPassword(String password) async {
    final email = currentUser?.email;
    if (email == null) return false;
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
      return true;
    } on AuthException {
      return false;
    }
  }

  Future<void> deleteAccount() => _client.rpc<void>('delete_my_account');

  // Update profile metadata (username, avatar_url)
  Future<void> updateProfile({String? displayName, String? avatarUrl}) async {
    final Map<String, dynamic> data = {};
    if (displayName != null) data['username'] = displayName;
    if (avatarUrl != null) data['avatar_url'] = avatarUrl;
    if (data.isNotEmpty) {
      await _client.auth.updateUser(UserAttributes(data: data));
    }
  }
}

// Provider for Auth Service
final authServiceProvider = Provider<SupabaseAuthService>((ref) {
  return SupabaseAuthService();
});

// Stream Provider to listen to active user sessions
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

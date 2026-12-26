/// The server for accounts and sync. The key is the public one of the project:
/// what a person may read or change is decided by the rules in supabase_schema.sql.
///
/// Another server can be set when building:
/// flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://dqzzxycthbpuwkqwhwcq.supabase.co',
  );
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRxenp4eWN0aGJwdXdrcXdod2NxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQxNzM4MTAsImV4cCI6MjA5OTc0OTgxMH0.votfbvTgqrvhfMVWbSU3Gk4VeYO8H0MN-TqrUiab1jM',
  );

  /// Set once the server library has started. Without it the app works on this phone only.
  static bool isReady = false;

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}

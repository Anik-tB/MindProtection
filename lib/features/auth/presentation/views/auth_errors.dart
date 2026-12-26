import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns an error of the sign-in into words for the person.
String describeAuthError(Object error) {
  if (error is AuthException) {
    final text = error.message.toLowerCase();
    if (text.contains('invalid login')) return 'The email or the password is not right.';
    if (text.contains('not confirmed')) return 'Please open the link in the email we sent you first.';
    if (text.contains('already registered')) return 'There is already an account with this email.';
    if (text.contains('rate limit') || error.statusCode == '429') return 'Too many tries. Please wait a few minutes.';
    if (text.contains('socket') || text.contains('host lookup') || text.contains('connection')) {
      return 'There is no connection to the server.';
    }
    return error.message;
  }
  return 'This did not work. Check your connection and try again.';
}

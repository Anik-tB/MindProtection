import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/settings/app_settings.dart';

class PinSecurityState {
  const PinSecurityState({
    this.pinHash = '',
    this.isStartupLockEnabled = false,
    this.isSettingGuardEnabled = false,
    this.isFocusExitGuardEnabled = false,
    this.isScrambledKeypadEnabled = true,
    this.incorrectAttempts = 0,
    this.lockoutUntil,
  });

  final String pinHash;
  final bool isStartupLockEnabled;
  final bool isSettingGuardEnabled;
  final bool isFocusExitGuardEnabled;
  final bool isScrambledKeypadEnabled;
  final int incorrectAttempts;
  final DateTime? lockoutUntil;

  bool get hasPin => pinHash.isNotEmpty;
  bool get isLockedOut => lockoutUntil != null && lockoutUntil!.isAfter(DateTime.now());

  int get lockoutSecondsRemaining =>
      isLockedOut ? (lockoutUntil!.difference(DateTime.now()).inMilliseconds / 1000).ceil() : 0;

  PinSecurityState copyWith({
    String? pinHash,
    bool? isStartupLockEnabled,
    bool? isSettingGuardEnabled,
    bool? isFocusExitGuardEnabled,
    bool? isScrambledKeypadEnabled,
  }) =>
      PinSecurityState(
        pinHash: pinHash ?? this.pinHash,
        isStartupLockEnabled: isStartupLockEnabled ?? this.isStartupLockEnabled,
        isSettingGuardEnabled: isSettingGuardEnabled ?? this.isSettingGuardEnabled,
        isFocusExitGuardEnabled: isFocusExitGuardEnabled ?? this.isFocusExitGuardEnabled,
        isScrambledKeypadEnabled: isScrambledKeypadEnabled ?? this.isScrambledKeypadEnabled,
        incorrectAttempts: incorrectAttempts,
        lockoutUntil: lockoutUntil,
      );

  PinSecurityState withAttempts(int attempts, DateTime? until) => PinSecurityState(
        pinHash: pinHash,
        isStartupLockEnabled: isStartupLockEnabled,
        isSettingGuardEnabled: isSettingGuardEnabled,
        isFocusExitGuardEnabled: isFocusExitGuardEnabled,
        isScrambledKeypadEnabled: isScrambledKeypadEnabled,
        incorrectAttempts: attempts,
        lockoutUntil: until,
      );
}

/// PBKDF2 with HMAC-SHA256, for one block of 32 bytes.
String _stretch((String pin, String salt, int rounds) input) {
  final (pin, salt, rounds) = input;
  final hmac = Hmac(sha256, utf8.encode(pin));
  var block = hmac.convert([...base64.decode(salt), 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(block);
  for (var i = 1; i < rounds; i++) {
    block = hmac.convert(block).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= block[j];
    }
  }
  return base64.encode(result);
}

/// The PIN lock. Its state is known from the first moment, because the settings
/// are read before the app is drawn.
///
/// A PIN of four digits can always be guessed by somebody who has copied the
/// files of the phone. It keeps other people out of the open app, and it makes
/// one think again before a guard is switched off.
class PinSecurityNotifier extends StateNotifier<PinSecurityState> {
  PinSecurityNotifier(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static const _pinKey = 'security_pin';
  static const _oldPinKey = 'security_pin_hash_sha256';
  static const _oldestPinKey = 'security_pin_hash';
  static const _attemptsKey = 'security_attempts';
  static const _lockoutKey = 'security_lockout_until';
  static const _startupKey = 'security_startup_lock';
  static const _settingKey = 'security_setting_guard';
  static const _focusExitKey = 'security_focus_exit_guard';
  static const _scrambledKey = 'security_scrambled_keypad';
  static const _rounds = 20000;

  static PinSecurityState _read(SharedPreferences prefs) {
    final until = prefs.getInt(_lockoutKey);
    final hash = [prefs.getString(_pinKey), prefs.getString(_oldPinKey), prefs.getString(_oldestPinKey)]
        .firstWhere((h) => h != null && h.isNotEmpty, orElse: () => '')!;
    return PinSecurityState(
      pinHash: hash,
      isStartupLockEnabled: prefs.getBool(_startupKey) ?? false,
      isSettingGuardEnabled: prefs.getBool(_settingKey) ?? false,
      isFocusExitGuardEnabled: prefs.getBool(_focusExitKey) ?? false,
      isScrambledKeypadEnabled: prefs.getBool(_scrambledKey) ?? true,
      incorrectAttempts: prefs.getInt(_attemptsKey) ?? 0,
      lockoutUntil: until == null ? null : DateTime.fromMillisecondsSinceEpoch(until),
    );
  }

  static String _saltedSha256(String pin) {
    const salt = 'MindProtection_SALT_#2026_FORTRESS_V3_';
    return sha256.convert(utf8.encode('$salt$pin$salt')).toString();
  }

  static String _firstVersion(String pin) {
    var hash = 5381;
    for (final unit in pin.codeUnits) {
      hash = ((hash << 5) + hash) + unit;
    }
    return hash.toRadixString(16);
  }

  Future<bool> setPin(String newPin) async {
    if (!RegExp(r'^\d{4}$').hasMatch(newPin)) return false;
    final random = Random.secure();
    final salt = base64.encode(List.generate(16, (_) => random.nextInt(256)));
    final hash = 'v4:$_rounds:$salt:${await compute(_stretch, (newPin, salt, _rounds))}';
    await _prefs.setString(_pinKey, hash);
    await _prefs.remove(_oldPinKey);
    await _prefs.remove(_oldestPinKey);
    state = state.copyWith(pinHash: hash);
    await _setAttempts(0, null);
    return true;
  }

  Future<void> clearPin() async {
    for (final key in [
      _pinKey, _oldPinKey, _oldestPinKey, _attemptsKey, _lockoutKey, //
      _startupKey, _settingKey, _focusExitKey, _scrambledKey,
    ]) {
      await _prefs.remove(key);
    }
    state = const PinSecurityState();
  }

  Future<bool> _matches(String pin) async {
    final saved = state.pinHash;
    if (!saved.startsWith('v4:')) return saved == _saltedSha256(pin) || saved == _firstVersion(pin);
    final parts = saved.split(':');
    final mine = await compute(_stretch, (pin, parts[2], int.parse(parts[1])));
    var difference = mine.length ^ parts[3].length;
    for (var i = 0; i < min(mine.length, parts[3].length); i++) {
      difference |= mine.codeUnitAt(i) ^ parts[3].codeUnitAt(i);
    }
    return difference == 0;
  }

  Future<bool> verifyPin(String pin) async {
    if (state.isLockedOut || !state.hasPin) return false;
    if (await _matches(pin)) {
      if (!state.pinHash.startsWith('v4:')) await setPin(pin);
      await _setAttempts(0, null);
      return true;
    }
    final attempts = state.incorrectAttempts + 1;
    final pause = switch (attempts) {
      >= 10 => const Duration(minutes: 15),
      >= 7 => const Duration(minutes: 3),
      >= 5 => const Duration(seconds: 30),
      _ => null,
    };
    await _setAttempts(attempts, pause == null ? null : DateTime.now().add(pause));
    return false;
  }

  /// Written to the phone, so that closing the app does not end the pause.
  Future<void> _setAttempts(int attempts, DateTime? until) async {
    state = state.withAttempts(attempts, until);
    await _prefs.setInt(_attemptsKey, attempts);
    until == null ? await _prefs.remove(_lockoutKey) : await _prefs.setInt(_lockoutKey, until.millisecondsSinceEpoch);
  }

  Future<void> toggleStartupLock(bool enabled) async {
    await _prefs.setBool(_startupKey, enabled);
    state = state.copyWith(isStartupLockEnabled: enabled);
  }

  Future<void> toggleSettingGuard(bool enabled) async {
    await _prefs.setBool(_settingKey, enabled);
    state = state.copyWith(isSettingGuardEnabled: enabled);
  }

  Future<void> toggleFocusExitGuard(bool enabled) async {
    await _prefs.setBool(_focusExitKey, enabled);
    state = state.copyWith(isFocusExitGuardEnabled: enabled);
  }

  Future<void> toggleScrambledKeypad(bool enabled) async {
    await _prefs.setBool(_scrambledKey, enabled);
    state = state.copyWith(isScrambledKeypadEnabled: enabled);
  }
}

final pinSecurityProvider = StateNotifierProvider<PinSecurityNotifier, PinSecurityState>(
  (ref) => PinSecurityNotifier(ref.watch(sharedPreferencesProvider)),
);

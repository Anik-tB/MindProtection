import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_protection/features/security/presentation/viewmodels/pin_security_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;

  Future<PinSecurityNotifier> open([Map<String, Object>? values]) async {
    if (values != null) SharedPreferences.setMockInitialValues(values);
    prefs = await SharedPreferences.getInstance();
    return PinSecurityNotifier(prefs);
  }

  test('starts without a PIN', () async {
    final pin = await open({});
    expect(pin.state.hasPin, isFalse);
    expect(pin.state.isLockedOut, isFalse);
    expect(await pin.verifyPin(''), isFalse);
  });

  test('only takes four digits and never saves them readable', () async {
    final pin = await open({});
    expect(await pin.setPin('12a4'), isFalse);
    expect(await pin.setPin('12345'), isFalse);
    expect(await pin.setPin('1234'), isTrue);
    final first = pin.state.pinHash;
    expect(first, isNot(contains('1234')));
    expect(await pin.verifyPin('1234'), isTrue);
    expect(await pin.verifyPin('4321'), isFalse);
    await pin.setPin('1234');
    expect(pin.state.pinHash, isNot(first), reason: 'each PIN has its own salt');
  });

  test('is known at once after a new start', () async {
    final pin = await open({});
    await pin.setPin('1234');
    await pin.toggleStartupLock(true);
    final again = await open();
    expect(again.state.hasPin, isTrue);
    expect(again.state.isStartupLockEnabled, isTrue);
    expect(await again.verifyPin('1234'), isTrue);
  });

  test('five wrong tries pause for 30 seconds, also after a new start', () async {
    final pin = await open({});
    await pin.setPin('1234');
    for (var i = 0; i < 4; i++) {
      await pin.verifyPin('0000');
    }
    expect(pin.state.isLockedOut, isFalse);
    await pin.verifyPin('0000');
    expect(pin.state.lockoutSecondsRemaining, inInclusiveRange(28, 30));
    expect(await pin.verifyPin('1234'), isFalse);
    final again = await open();
    expect(again.state.isLockedOut, isTrue);
    expect(again.state.incorrectAttempts, 5);
  });

  test('a PIN of version 1.0 still works and is saved in the new way', () async {
    const salt = 'MindProtection_SALT_#2026_FORTRESS_V3_';
    final old = sha256.convert(utf8.encode('${salt}2468$salt')).toString();
    final pin = await open({'security_pin_hash_sha256': old});
    expect(await pin.verifyPin('1111'), isFalse);
    expect(await pin.verifyPin('2468'), isTrue);
    expect(pin.state.pinHash, startsWith('v4:'));
    expect(prefs.containsKey('security_pin_hash_sha256'), isFalse);
    expect(await pin.verifyPin('2468'), isTrue);
  });

  test('removing the PIN removes everything', () async {
    final pin = await open({});
    await pin.setPin('1234');
    await pin.toggleSettingGuard(true);
    await pin.clearPin();
    expect((await open()).state.hasPin, isFalse);
    expect(prefs.getKeys(), isEmpty);
  });
}

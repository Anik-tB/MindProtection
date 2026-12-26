import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/page_kit.dart';
import '../../blocking/data/models/block_policy.dart';
import '../../blocking/presentation/viewmodels/app_blocker_notifier.dart';
import 'viewmodels/pin_security_provider.dart';
import 'views/pin_verification_screen.dart';

/// True at once when no PIN is set.
Future<bool> askForPin(BuildContext context, WidgetRef ref, {required String title}) async {
  if (!ref.read(pinSecurityProvider).hasPin) return true;
  final ok = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => PinVerificationScreen(isModal: true, title: title)),
  );
  return ok == true;
}

/// Changes what is blocked. A change that takes protection away asks for the
/// PIN when the guard is on; one that adds protection never does.
Future<bool> changePolicy(
  BuildContext context,
  WidgetRef ref,
  BlockPolicy Function(BlockPolicy policy) change,
) async {
  final now = ref.read(blockPolicyProvider);
  if (ref.read(pinSecurityProvider).isSettingGuardEnabled && now.isLoosenedBy(change(now))) {
    if (!await askForPin(context, ref, title: 'Enter your PIN to loosen a block')) return false;
  }
  await ref.read(blockPolicyProvider.notifier).change(change);
  return true;
}

/// Asks twice for a new PIN and saves it.
Future<bool> createPin(BuildContext context, WidgetRef ref) async {
  String? four(String value) => RegExp(r'^\d{4}$').hasMatch(value) ? null : 'Please enter four digits.';
  final pin = await askText(context,
      title: 'New PIN', label: 'Four digits', action: 'Next', obscure: true, maxLength: 4, keyboard: TextInputType.number, check: four);
  if (pin == null || !context.mounted) return false;
  final again = await askText(context,
      title: 'Repeat the PIN',
      label: 'Four digits',
      obscure: true,
      maxLength: 4,
      keyboard: TextInputType.number,
      check: (value) => value == pin ? null : 'This is not the same PIN.');
  if (again == null) return false;
  return ref.read(pinSecurityProvider.notifier).setPin(pin);
}

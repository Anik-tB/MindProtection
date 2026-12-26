import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../blocking/data/services/android_blocking_service.dart';
import '../../../security/presentation/pin_gate.dart';
import '../../../wellbeing/presentation/views/breathing_exercises_view.dart';
import '../viewmodels/recovery_notifier.dart';
import 'emergency_sos_grounding_modal.dart';

/// Opens a message to the partner that is ready to send. The person sends it.
Future<void> textPartner(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(appSettingsProvider);
  var number = settings.partnerNumber;
  if (number.isEmpty) {
    final entered = await askText(context,
        title: 'Who can help you?',
        label: 'Phone number',
        hint: 'Of a person you trust',
        keyboard: TextInputType.phone,
        check: (v) => RegExp(r'^\+?[\d\s()-]{5,20}$').hasMatch(v.trim()) ? null : 'This is not a phone number.');
    if (entered == null || !context.mounted) return;
    number = entered.trim();
    await ref.read(appSettingsProvider.notifier).set('partner_number', number);
  }
  final opened = await AndroidBlockingService.sendText(
      number, 'I am having a hard moment right now. Can you call me or write to me?');
  if (!opened && context.mounted) showNote(context, 'No message app could be opened. The number is $number.', isError: true);
}

/// Shown while the emergency shield is on. The end is a time on the clock, so
/// closing the app neither ends nor prolongs it.
class EmergencyLockOverlay extends ConsumerStatefulWidget {
  const EmergencyLockOverlay({super.key, required this.until});
  final DateTime until;

  @override
  ConsumerState<EmergencyLockOverlay> createState() => _EmergencyLockOverlayState();
}

class _EmergencyLockOverlayState extends ConsumerState<EmergencyLockOverlay> {
  late final _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(DateTime.now());
    final seconds = left.isNegative ? 0 : left.inSeconds;
    final text = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 32, 20, 145), children: [
      Icon(Icons.shield_rounded, size: 64, color: AppTheme.primary),
      const SizedBox(height: 12),
      Text('Emergency Shield', textAlign: TextAlign.center, style: text.displayMedium),
      const SizedBox(height: 8),
      Text(
        'Every app is closed except the phone, messages and MindProtection. An urge mostly passes within this time.',
        textAlign: TextAlign.center,
        style: text.bodyMedium,
      ),
      const SizedBox(height: 28),
      Center(
        child: SizedBox.square(
          dimension: 190,
          child: Stack(fit: StackFit.expand, children: [
            CircularProgressIndicator(
              value: seconds / kShieldDuration.inSeconds,
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              backgroundColor: AppTheme.surfaceTint,
            ),
            Center(
              child: Text(
                '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
                style: text.displayLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 28),
      LiquidGlassPanel(
        child: Column(children: [
          SettingLink(
            icon: Icons.air_rounded,
            title: 'Breathe',
            subtitle: 'A guided exercise of a few minutes',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BreathingExercisesView())),
          ),
          SettingLink(
            icon: Icons.visibility_rounded,
            title: 'Ground yourself',
            subtitle: 'Five senses, step by step',
            onTap: () => showDialog<void>(context: context, builder: (_) => const EmergencySosGroundingModal()),
          ),
          SettingLink(
            icon: Icons.sms_rounded,
            title: 'Write to someone you trust',
            subtitle: 'Opens a message that is ready to send',
            onTap: () => textPartner(context, ref),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      TextButton(
        onPressed: () async {
          final yes = await confirm(context,
              title: 'End the shield now?',
              text: 'If the urge is still there, stay for a few more minutes. It gets easier.',
              action: 'End it');
          if (!yes || !context.mounted) return;
          if (!await askForPin(context, ref, title: 'Enter your PIN to end the shield') || !context.mounted) return;
          await changePolicy(context, ref, (p) => p.copyWith(emergencyUntil: 0));
        },
        child: const Text('End earlier'),
      ),
    ]);
  }
}

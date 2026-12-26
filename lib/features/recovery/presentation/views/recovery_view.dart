import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../ai_coach/presentation/viewmodels/smart_insights_provider.dart';
import '../../../blocking/data/services/android_blocking_service.dart';
import '../../../blocking/presentation/viewmodels/app_blocker_notifier.dart';
import '../../../blocking/presentation/views/app_blocker_view.dart';
import '../../../security/presentation/pin_gate.dart';
import '../../data/models/recovery_event_model.dart';
import '../../domain/trigger_stats.dart';
import '../viewmodels/recovery_notifier.dart';
import 'emergency_lock_overlay.dart';
import 'emergency_sos_grounding_modal.dart';
import 'relapse_trigger_journal_modal.dart';

String shortDate(DateTime time) {
  final t = time.toLocal();
  return '${t.day}.${t.month}.${t.year}, ${clock(t.hour * 60 + t.minute)}';
}

class RecoveryView extends ConsumerStatefulWidget {
  const RecoveryView({super.key});

  @override
  ConsumerState<RecoveryView> createState() => _RecoveryViewState();
}

class _RecoveryViewState extends ConsumerState<RecoveryView> with WidgetsBindingObserver {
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
    // Coming back from the settings of the phone.
    if (state == AppLifecycleState.resumed) ref.invalidate(blockerRightsProvider);
  }

  void _open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> _startShield() async {
    final rights = await ref.read(blockerRightsProvider.future);
    if (!mounted) return;
    final yes = await confirm(context,
        title: 'Start the Emergency Shield?',
        text: rights.accessibility
            ? 'For 15 minutes every app is closed except the phone, messages and MindProtection.'
            : 'Android does not allow MindProtection to close apps yet, so the shield can only be a timer with help '
                'inside this app. You can change this under "App blocker".',
        action: 'Start');
    if (yes) await startShield(ref.read(blockPolicyProvider.notifier));
  }

  Future<void> _changeStart(DateTime now) async {
    final day = await showDatePicker(
        context: context, initialDate: now, firstDate: DateTime(2000), lastDate: DateTime.now(), helpText: 'Free since');
    if (day != null) await ref.read(recoveryNotifierProvider.notifier).setStart(day);
  }

  @override
  Widget build(BuildContext context) {
    final until = ref.watch(shieldUntilProvider);
    if (until != null && until.isAfter(DateTime.now())) {
      return SafeArea(child: EmergencyLockOverlay(until: until));
    }
    final row = ref.watch(recoveryNotifierProvider).value;
    final events = ref.watch(recoveryEventsProvider).value ?? const <RecoveryEventModel>[];
    final stats = TriggerStats(events);
    final policy = ref.watch(blockPolicyProvider);
    final rights = ref.watch(blockerRightsProvider).value ?? const BlockerRights();
    final text = Theme.of(context).textTheme;
    final streak = row?.currentStreakDays ?? 0;
    final next = nextMilestone(streak);

    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 145), children: [
        const AppPageHeader(title: 'Recovery', subtitle: 'One day at a time', icon: Icons.shield_rounded),
        const SizedBox(height: 18),
        LiquidGlassPanel(
          child: Column(children: [
            Row(children: [
              SizedBox.square(
                dimension: 96,
                child: Stack(fit: StackFit.expand, children: [
                  CircularProgressIndicator(
                      value: streak / next, strokeWidth: 8, strokeCap: StrokeCap.round, backgroundColor: AppTheme.surfaceTint),
                  Center(child: Text('$streak', style: text.displayLarge)),
                ]),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(streak == 1 ? 'day free' : 'days free', style: text.titleLarge),
                  const SizedBox(height: 4),
                  Text('Next mark: $next days. Best so far: ${row?.longestStreakDays ?? 0}.', style: text.bodyMedium),
                  if (row != null)
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => _changeStart(row.sobrietyStartDate),
                      child: const Text('Change the start date'),
                    ),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _open(const RecoveryJournalView(isRelapse: false)),
                  child: const FittedBox(fit: BoxFit.scaleDown, child: Text('I resisted')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _open(const RecoveryJournalView(isRelapse: true)),
                  child: const FittedBox(fit: BoxFit.scaleDown, child: Text('I relapsed')),
                ),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        PanelGroup(title: 'Help right now', children: [
          SettingLink(
            icon: Icons.gpp_maybe_rounded,
            color: AppTheme.error,
            title: 'Emergency Shield',
            subtitle: 'Closes all apps for 15 minutes',
            onTap: _startShield,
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
            onTap: () => textPartner(context, ref),
          ),
        ]),
        const SizedBox(height: 14),
        PanelGroup(
          title: 'Guards',
          hint: rights.accessibility ? null : 'These need a right from Android. Open "App blocker" to give it.',
          children: [
            SettingSwitch(
              icon: Icons.no_adult_content_rounded,
              title: 'Adult websites',
              subtitle: 'Closes known adult sites and searches in the browser',
              value: policy.adultFilter,
              onChanged: (on) => changePolicy(context, ref, (p) => p.copyWith(adultFilter: on)),
            ),
            SettingSwitch(
              icon: Icons.videocam_off_rounded,
              title: 'Short videos',
              subtitle: 'Leaves Shorts and Reels, the rest of the app stays open',
              value: policy.shortsFilter,
              onChanged: (on) => changePolicy(context, ref, (p) => p.copyWith(shortsFilter: on)),
            ),
            SettingLink(
              icon: Icons.apps_rounded,
              title: 'App blocker',
              subtitle: 'Apps, daily limits, schedules and websites',
              onTap: () => _open(const AppBlockerView()),
            ),
            SettingLink(
              icon: Icons.delete_forever_rounded,
              title: 'Protection against removal',
              subtitle: rights.admin
                  ? 'On. It can be ended in the security settings of the phone.'
                  : 'Makes the app a device administrator, so it cannot be removed in a weak moment',
              trailing: rights.admin ? Icon(Icons.check_circle_rounded, color: AppTheme.primary) : null,
              onTap: rights.admin
                  ? null
                  : () async {
                      await AndroidBlockingService.requestDeviceAdminPermission();
                      ref.invalidate(blockerRightsProvider);
                    },
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (events.isNotEmpty) ...[
          PanelGroup(title: 'What your journal shows', children: [
            Text('${stats.urges} ${stats.urges == 1 ? 'urge' : 'urges'} resisted, '
                '${stats.relapses} ${stats.relapses == 1 ? 'relapse' : 'relapses'}.'),
            const SizedBox(height: 10),
            for (final item in stats.byTrigger.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [Expanded(child: Text(item.name)), Text('${item.count}')]),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: item.count / stats.byTrigger.first.count,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    backgroundColor: AppTheme.surfaceTint,
                  ),
                ]),
              ),
            if (stats.riskyHours case final risky?)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Most moments come between ${risky.from}:00 and ${risky.to}:00.'),
              ),
          ]),
          const SizedBox(height: 14),
        ],
        PanelGroup(
          title: 'Journal',
          hint: events.isEmpty ? 'Nothing written yet.' : null,
          children: [
            for (final event in events.take(20))
              SettingLink(
                icon: event.isRelapse ? Icons.restart_alt_rounded : Icons.check_circle_outline_rounded,
                color: event.isRelapse ? AppTheme.warning : AppTheme.primary,
                title: '${event.isRelapse ? 'Relapse' : 'Resisted'}: ${event.trigger}',
                subtitle: [
                  shortDate(event.time),
                  if (event.intensity != null) 'strength ${event.intensity} of 10',
                  if (event.feeling != null) event.feeling!.toLowerCase(),
                  if (event.note != null) event.note!,
                  if (event.plan != null) 'Plan: ${event.plan}',
                ].join(' · '),
                trailing: IconButton(
                  tooltip: 'Delete this entry',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () async {
                    if (await confirm(context,
                        title: 'Delete this entry?',
                        text: 'Your streak does not change.',
                        action: 'Delete',
                        isDanger: true)) {
                      await ref.read(recoveryNotifierProvider.notifier).deleteEvent(event.id);
                    }
                  },
                ),
              ),
          ],
        ),
      ]),
    );
  }
}

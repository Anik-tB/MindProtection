import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/cloud_sync_notifier.dart';
import '../../../../core/network/supabase_auth_service.dart';
import '../../../../core/services/account_data_service.dart';
import '../../../../core/services/data_export_service.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../blocking/data/services/android_blocking_service.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../../gamification/presentation/views/achievements_vault_view.dart';
import '../../../notifications/presentation/views/notifications_reminders_view.dart';
import '../../../recovery/presentation/viewmodels/recovery_notifier.dart';
import '../../../recovery/presentation/views/recovery_view.dart' show shortDate;
import '../../../security/presentation/pin_gate.dart';
import '../../../security/presentation/viewmodels/pin_security_provider.dart';
import '../../../theme/presentation/views/theme_customizer_view.dart';
import 'auth_errors.dart';
import 'data_info_view.dart';

const kEmblems = ['🛡️', '⚔️', '🔥', '🌌', '⚡', '🏔️', '🌱', '🦉', '🐢', '🚀'];

/// Lets the person save or send a text; where Android is missing it is copied.
Future<void> shareOrCopy(BuildContext context, String title, String text) async {
  if (await AndroidBlockingService.shareText(title, text)) return;
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showNote(context, 'Copied. Paste it into a file to keep it.');
}

class ProfileAccountView extends ConsumerWidget {
  const ProfileAccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authStateProvider);
    final settings = ref.watch(appSettingsProvider);
    final change = ref.read(appSettingsProvider.notifier).set;
    final user = ref.watch(authServiceProvider).currentUser;
    final game = ref.watch(gamificationProvider);
    final streak = ref.watch(recoveryNotifierProvider).value?.currentStreakDays ?? 0;
    final pin = ref.watch(pinSecurityProvider);
    final pins = ref.read(pinSecurityProvider.notifier);
    void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    return SubPage(title: 'Profile', children: [
      LiquidGlassPanel(
        child: Column(children: [
          Row(children: [
            Text(settings.avatar, style: const TextStyle(fontSize: 44)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(settings.name, style: Theme.of(context).textTheme.titleLarge),
                Text(user?.email ?? 'Without an account', style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
            IconButton(
              tooltip: 'Change the name',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () async {
                final name = await askText(context,
                    title: 'Your name',
                    label: 'Name',
                    initial: settings.name,
                    maxLength: 30,
                    check: (v) => v.trim().length < 2 ? 'At least two characters.' : null);
                if (name != null) await change('user_profile_name', name.trim());
              },
            ),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 4, children: [
            for (final emblem in kEmblems)
              ChoiceChip(
                showCheckmark: false,
                label: Text(emblem, style: const TextStyle(fontSize: 18)),
                selected: emblem == settings.avatar,
                onSelected: (_) => change('user_profile_avatar', emblem),
              ),
          ]),
          const SizedBox(height: 10),
          Text('Level ${game.level} · ${game.coins} coins · $streak ${streak == 1 ? 'day' : 'days'} free',
              style: Theme.of(context).textTheme.bodyMedium),
        ]),
      ),
      if (user == null) _GuestPanel(isAvailable: ref.watch(authServiceProvider).isAvailable) else const _SyncPanel(),
      PanelGroup(title: 'App', children: [
        SettingLink(icon: Icons.notifications_rounded, title: 'Reminders', onTap: () => open(const NotificationsRemindersView())),
        SettingLink(icon: Icons.palette_rounded, title: 'Colours', onTap: () => open(const ThemeCustomizerView())),
        SettingLink(icon: Icons.emoji_events_rounded, title: 'Achievements', onTap: () => open(const AchievementsVaultView())),
        SettingSwitch(
            icon: Icons.vibration_rounded,
            title: 'Vibration',
            value: settings.haptics,
            onChanged: (on) => change('app_haptics_enabled', on)),
        SettingLink(
          icon: Icons.timer_rounded,
          title: 'Focus goal',
          subtitle: '${duration(settings.focusGoalMinutes)} a day',
          onTap: () async {
            final text = await askText(context,
                title: 'Focus goal',
                label: 'Minutes a day',
                initial: '${settings.focusGoalMinutes}',
                keyboard: TextInputType.number,
                check: (v) => (int.tryParse(v) ?? 0) < 10 || int.parse(v) > 600 ? 'From 10 to 600.' : null);
            if (text != null) await change('focus_goal_minutes', int.parse(text));
          },
        ),
        SettingLink(
          icon: Icons.water_drop_rounded,
          title: 'Water goal',
          subtitle: '${settings.waterGoalLiters.toStringAsFixed(1)} l a day',
          onTap: () async {
            double? liters(String v) => double.tryParse(v.replaceAll(',', '.'));
            final text = await askText(context,
                title: 'Water goal',
                label: 'Litres a day',
                initial: '${settings.waterGoalLiters}',
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                check: (v) => (liters(v) ?? 0) < 0.5 || liters(v)! > 6 ? 'From 0.5 to 6.' : null);
            if (text != null) await change('water_goal_liters', liters(text)!);
          },
        ),
      ]),
      PanelGroup(title: 'Person you trust', hint: 'For the message in a hard moment. You always send it yourself.', children: [
        SettingLink(
          icon: Icons.contact_phone_rounded,
          title: settings.partnerNumber.isEmpty ? 'Add a phone number' : settings.partnerNumber,
          onTap: () async {
            final number = await askText(context,
                title: 'Phone number',
                label: 'Leave it empty to remove it',
                initial: settings.partnerNumber,
                keyboard: TextInputType.phone,
                check: (v) =>
                    v.trim().isEmpty || RegExp(r'^\+?[\d\s()-]{5,20}$').hasMatch(v.trim()) ? null : 'This is not a phone number.');
            if (number != null) await change('partner_number', number.trim());
          },
        ),
      ]),
      PanelGroup(
        title: 'PIN',
        hint: pin.hasPin ? null : 'Four digits that lock the app or make it harder to switch a guard off.',
        children: [
          if (!pin.hasPin)
            FilledButton(
              onPressed: () async {
                if (await createPin(context, ref) && context.mounted) showNote(context, 'Your PIN is set.');
              },
              child: const Text('Set a PIN'),
            )
          else ...[
            for (final (title, subtitle, icon, value, set) in [
              ('Lock the app', 'Asks when you open it or come back later', Icons.lock_rounded, pin.isStartupLockEnabled, pins.toggleStartupLock),
              ('Protect the guards', 'Asks before a block is loosened', Icons.shield_rounded, pin.isSettingGuardEnabled, pins.toggleSettingGuard),
              ('Protect focus sessions', 'Asks before a session is stopped', Icons.timer_off_rounded, pin.isFocusExitGuardEnabled, pins.toggleFocusExitGuard),
              ('Mix the digits', 'So nobody can guess it from your fingers', Icons.shuffle_rounded, pin.isScrambledKeypadEnabled, pins.toggleScrambledKeypad),
            ])
              SettingSwitch(
                icon: icon,
                title: title,
                subtitle: subtitle,
                value: value,
                onChanged: (on) async {
                  if (on || await askForPin(context, ref, title: 'Enter your PIN')) await set(on);
                },
              ),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(
                onPressed: () async {
                  if (await askForPin(context, ref, title: 'Enter your old PIN') &&
                      context.mounted &&
                      await createPin(context, ref) &&
                      context.mounted) {
                    showNote(context, 'Your new PIN is set.');
                  }
                },
                child: const Text('Change'),
              ),
              TextButton(
                onPressed: () async {
                  if (await askForPin(context, ref, title: 'Enter your PIN to remove it')) await pins.clearPin();
                },
                child: const Text('Remove'),
              ),
            ]),
          ],
          const SizedBox(height: 6),
        ],
      ),
      PanelGroup(title: 'Privacy', children: [
        SettingSwitch(
          icon: Icons.visibility_off_rounded,
          title: 'Hide the content',
          subtitle: 'No screenshots, and an empty picture in the list of open apps',
          value: settings.privateScreen,
          onChanged: (on) async {
            await change('private_screen', on);
            await AndroidBlockingService.setPrivateScreen(on);
          },
        ),
        if (user != null)
          SettingSwitch(
            icon: Icons.cloud_upload_rounded,
            title: 'Copy the recovery journal to my account',
            subtitle: 'Off: it stays on this phone',
            value: settings.syncRecovery,
            onChanged: (on) => change('sync_recovery', on),
          ),
        SettingLink(icon: Icons.info_outline_rounded, title: 'What happens with my data?', onTap: () => open(const DataInfoView())),
      ]),
      const _BackupPanel(),
      if (user != null) const _AccountPanel(),
    ]);
  }
}

class _GuestPanel extends ConsumerWidget {
  const _GuestPanel({required this.isAvailable});
  final bool isAvailable;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PanelGroup(
        title: 'Account',
        hint: isAvailable
            ? 'With an account your data is on all your devices. What you entered so far is taken along.'
            : 'This version of the app was made without a server. Everything stays on this phone.',
        children: [
          if (isAvailable)
            FilledButton(
              onPressed: () async {
                await ref.read(appSettingsProvider.notifier).set('guest_mode', false);
                if (context.mounted) Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Sign in or create an account'),
            ),
          const SizedBox(height: 6),
        ],
      );
}

class _SyncPanel extends ConsumerWidget {
  const _SyncPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(cloudSyncNotifierProvider);
    final last = sync.lastSyncedAt;
    return PanelGroup(
      title: 'Copy in your account',
      hint: sync.isSyncing
          ? 'Working…'
          : sync.failed.isNotEmpty
              ? 'Not copied: ${sync.failed.join(', ')}. Nothing is lost, it is still on this phone.'
              : last == null
                  ? 'Not copied yet.'
                  : 'Everything was copied on ${shortDate(last)}.',
      children: [
        OutlinedButton.icon(
          onPressed: sync.isSyncing
              ? null
              : () async {
                  final ok = await ref.read(cloudSyncNotifierProvider.notifier).syncAllRepositories();
                  if (context.mounted) {
                    showNote(context, ok ? 'Everything is copied.' : 'Not everything could be copied. Try again later.',
                        isError: !ok);
                  }
                },
          icon: const Icon(Icons.sync_rounded),
          label: const Text('Sync now'),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _BackupPanel extends ConsumerWidget {
  const _BackupPanel();

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final text = await showDialog<String>(context: context, builder: (_) => const _PasteDialog());
    if (text == null || text.trim().isEmpty) return;
    try {
      final count = await ref.read(dataExportServiceProvider).importJson(text);
      if (context.mounted) showNote(context, '$count ${count == 1 ? 'entry' : 'entries'} restored.');
    } on BackupException catch (e) {
      if (context.mounted) showNote(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => PanelGroup(title: 'Backup', children: [
        SettingLink(
          icon: Icons.save_alt_rounded,
          title: 'Save everything',
          subtitle: 'One text with all entries, also the recovery journal. It is not encrypted.',
          onTap: () async {
            if (!await askForPin(context, ref, title: 'Enter your PIN to save a copy')) return;
            final text = await ref.read(dataExportServiceProvider).exportJson();
            if (context.mounted) await shareOrCopy(context, 'MindProtection backup', text);
          },
        ),
        SettingLink(
          icon: Icons.table_chart_rounded,
          title: 'Focus sessions as a table',
          subtitle: 'CSV, for a spreadsheet',
          onTap: () async {
            final text = await ref.read(dataExportServiceProvider).focusCsv();
            if (context.mounted) await shareOrCopy(context, 'Focus sessions', text);
          },
        ),
        SettingLink(
          icon: Icons.restore_rounded,
          title: 'Restore a backup',
          subtitle: 'Adds what is missing. Newer entries stay as they are.',
          onTap: () => _restore(context, ref),
        ),
        SettingLink(
          icon: Icons.delete_sweep_rounded,
          color: AppTheme.error,
          title: 'Reset the app',
          subtitle: 'Deletes everything on this phone',
          onTap: () async {
            final yes = await confirm(context,
                title: 'Delete everything on this phone?',
                text: 'Entries, settings, blocks and the PIN are deleted, and you are signed out. '
                    'What was copied to your account stays there.',
                action: 'Delete everything',
                isDanger: true);
            if (!yes || !context.mounted || !await askForPin(context, ref, title: 'Enter your PIN to reset the app')) return;
            await ref.read(accountDataServiceProvider).resetEverything();
            if (context.mounted) Navigator.popUntil(context, (route) => route.isFirst);
          },
        ),
      ]);
}

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Restore a backup'),
        content: TextField(
          controller: _text,
          maxLines: 6,
          decoration: const InputDecoration(hintText: 'Paste the text of the backup here'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, _text.text), child: const Text('Restore')),
        ],
      );
}

class _AccountPanel extends ConsumerWidget {
  const _AccountPanel();

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final sync = ref.read(cloudSyncNotifierProvider.notifier);
    await sync.syncAllRepositories();
    final waiting = await sync.waitingRows();
    if (!context.mounted) return;
    final journal = ref.read(appSettingsProvider).syncRecovery ? '' : ' Your recovery journal is only on this phone and is deleted.';
    final yes = await confirm(context,
        title: 'Sign out?',
        text: '${waiting == 0 ? 'Your entries are in your account and are removed from this phone.' : '$waiting changes could not be copied and would be lost. Connect to the internet and sync first.'}$journal',
        action: 'Sign out',
        isDanger: waiting > 0);
    if (!yes) return;
    await ref.read(accountDataServiceProvider).signOut();
    if (context.mounted) Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final password = await askText(context,
        title: 'Delete the account for good?',
        label: 'Your password',
        hint: 'All rows on the server and on this phone are deleted',
        action: 'Delete',
        obscure: true);
    if (password == null) return;
    try {
      if (!await ref.read(authServiceProvider).checkPassword(password)) {
        if (context.mounted) showNote(context, 'The password is not right.', isError: true);
        return;
      }
      await ref.read(accountDataServiceProvider).deleteAccount();
      if (context.mounted) Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (context.mounted) showNote(context, describeAuthError(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => PanelGroup(title: 'Account', children: [
        SettingLink(icon: Icons.logout_rounded, title: 'Sign out', onTap: () => _signOut(context, ref)),
        SettingLink(
          icon: Icons.person_off_rounded,
          color: AppTheme.error,
          title: 'Delete the account',
          onTap: () => _delete(context, ref),
        ),
      ]);
}

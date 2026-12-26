import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/page_kit.dart';
import '../../../security/presentation/pin_gate.dart';
import '../../data/models/block_policy.dart';
import '../../data/services/android_blocking_service.dart';
import '../viewmodels/app_blocker_notifier.dart';
import 'app_picker_view.dart';
import 'scheduled_blocking_rules_view.dart';

/// The rights that Android has to give before anything can be blocked.
class BlockerRights {
  const BlockerRights({this.accessibility = false, this.usage = false, this.vault = false, this.admin = false});
  final bool accessibility, usage, vault, admin;
}

final blockerRightsProvider = FutureProvider.autoDispose<BlockerRights>((ref) async => BlockerRights(
      accessibility: await AndroidBlockingService.checkAccessibilityPermission(),
      usage: await AndroidBlockingService.checkUsageStatsPermission(),
      vault: await AndroidBlockingService.checkNotificationListenerPermission(),
      admin: await AndroidBlockingService.checkDeviceAdminActive(),
    ));

class AppBlockerView extends ConsumerWidget {
  const AppBlockerView({super.key});

  Future<void> _pickApps(
    BuildContext context,
    WidgetRef ref,
    String title,
    Set<String> now,
    BlockPolicy Function(BlockPolicy policy, Set<String> apps) change,
  ) async {
    final apps = await pickApps(context, title: title, chosen: now);
    if (apps != null && context.mounted) await changePolicy(context, ref, (p) => change(p, apps));
  }

  Future<void> _setLimit(BuildContext context, WidgetRef ref, String pkg, String name) async {
    final now = ref.read(blockPolicyProvider).limits[pkg] ?? 30;
    var minutes = now.clamp(5, 240).toDouble();
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(name),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${duration(minutes.round())} a day', style: Theme.of(context).textTheme.titleLarge),
            Slider(
              value: minutes,
              min: 5,
              max: 240,
              divisions: 47,
              label: duration(minutes.round()),
              onChanged: (value) => setState(() => minutes = value),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, 0), child: const Text('No limit')),
            FilledButton(onPressed: () => Navigator.pop(context, minutes.round()), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    await changePolicy(context, ref, (p) {
      final limits = {...p.limits};
      chosen == 0 ? limits.remove(pkg) : limits[pkg] = chosen;
      return p.copyWith(limits: limits);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policy = ref.watch(blockPolicyProvider);
    final names = ref.watch(appNamesProvider);
    final rights = ref.watch(blockerRightsProvider).value ?? const BlockerRights();
    String list(Set<String> apps) =>
        apps.isEmpty ? 'No apps chosen' : (apps.map((p) => names[p] ?? p).toList()..sort()).join(', ');

    return SubPage(title: 'App blocker', children: [
      if (!rights.accessibility)
        PanelGroup(
          title: 'Blocking is not active yet',
          hint: 'Android has to allow it: open the settings, choose MindProtection and switch the service on. '
              'The app then sees which app is open and, in browsers, the address. This never leaves your phone.',
          children: [
            FilledButton(
              onPressed: () async {
                await AndroidBlockingService.requestAccessibilityPermission();
                ref.invalidate(blockerRightsProvider);
              },
              child: const Text('Open the settings'),
            ),
            const SizedBox(height: 6),
          ],
        ),
      PanelGroup(title: 'Apps', children: [
        SettingLink(
          icon: Icons.block_rounded,
          title: 'Always blocked',
          subtitle: list(policy.always),
          onTap: () => _pickApps(
              context, ref, 'Always blocked', policy.always, (p, apps) => p.copyWith(always: apps)),
        ),
        SettingLink(
          icon: Icons.timer_rounded,
          title: 'Blocked during focus sessions',
          subtitle: list(policy.focusPackages.isEmpty ? kDefaultFocusApps : policy.focusPackages),
          onTap: () => _pickApps(
              context,
              ref,
              'Blocked during focus',
              policy.focusPackages.isEmpty ? kDefaultFocusApps : policy.focusPackages,
              (p, apps) => p.copyWith(focusPackages: apps)),
        ),
        SettingLink(
          icon: Icons.calendar_month_rounded,
          title: 'Schedules',
          subtitle: policy.schedules.isEmpty
              ? 'For example at night or during school'
              : '${policy.schedules.where((s) => s.enabled).length} switched on',
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const ScheduledBlockingRulesView())),
        ),
      ]),
      PanelGroup(
        title: 'Daily limits',
        hint: rights.usage
            ? 'An app closes for the rest of the day when its time is used up.'
            : 'Limits need the right to see how long apps are used.',
        action: IconButton(
          tooltip: 'Add a limit',
          icon: const Icon(Icons.add_rounded),
          onPressed: () async {
            final apps = await pickApps(context, title: 'Apps with a limit', chosen: policy.limits.keys.toSet());
            if (apps == null || !context.mounted) return;
            await changePolicy(
                context, ref, (p) => p.copyWith(limits: {for (final a in apps) a: p.limits[a] ?? 30}));
          },
        ),
        children: [
          if (!rights.usage)
            OutlinedButton(
              onPressed: () async {
                await AndroidBlockingService.requestUsageStatsPermission();
                ref.invalidate(blockerRightsProvider);
              },
              child: const Text('Allow it in the settings'),
            ),
          for (final MapEntry(key: pkg, value: minutes) in policy.limits.entries)
            SettingLink(
              icon: Icons.hourglass_bottom_rounded,
              title: names[pkg] ?? pkg,
              subtitle: '${duration(minutes)} a day',
              onTap: () => _setLimit(context, ref, pkg, names[pkg] ?? pkg),
            ),
          if (policy.limits.isEmpty) const Text('No limits yet.'),
          const SizedBox(height: 6),
        ],
      ),
      PanelGroup(
        title: 'Websites',
        hint: 'Closes these sites and everything below them in the common browsers.',
        action: IconButton(
          tooltip: 'Add a website',
          icon: const Icon(Icons.add_rounded),
          onPressed: () async {
            final text = await askText(context,
                title: 'Block a website',
                label: 'Address',
                hint: 'example.com',
                action: 'Block',
                keyboard: TextInputType.url,
                check: (value) => cleanSite(value) == null ? 'This is not an address like example.com.' : null);
            if (text == null || !context.mounted) return;
            await changePolicy(
                context, ref, (p) => p.copyWith(blockedSites: {...p.blockedSites, cleanSite(text)!}));
          },
        ),
        children: [
          for (final site in policy.blockedSites.toList()..sort())
            SettingLink(
              icon: Icons.public_off_rounded,
              title: site,
              trailing: IconButton(
                tooltip: 'Remove $site',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => changePolicy(
                    context, ref, (p) => p.copyWith(blockedSites: {...p.blockedSites}..remove(site))),
              ),
            ),
          if (policy.blockedSites.isEmpty) const Text('No websites yet.'),
          const SizedBox(height: 6),
        ],
      ),
    ]);
  }
}

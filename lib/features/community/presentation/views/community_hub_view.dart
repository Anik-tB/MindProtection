import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../viewmodels/community_provider.dart';

const _rooms = [
  (name: 'Deep Work', icon: Icons.psychology_rounded, text: 'Study and work in silence'),
  (name: 'Calm Corner', icon: Icons.self_improvement_rounded, text: 'Reading, breathing, meditation'),
  (name: 'Phone Down', icon: Icons.phonelink_off_rounded, text: 'Put the phone away together'),
];

class CommunityHubView extends ConsumerWidget {
  const CommunityHubView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider);
    final notifier = ref.read(communityProvider.notifier);
    ref.listen(communityProvider.select((s) => s.nudges), (_, names) {
      if (names.isEmpty) return;
      showNote(context, '${names.toSet().join(', ')} cheered you on.');
      Future.microtask(notifier.clearNudges);
    });

    if (!notifier.isSignedIn) {
      return const SubPage(title: 'Community', children: [
        EmptyState(
          icon: Icons.groups_rounded,
          title: 'You use the app without an account',
          message: 'Sign in on your profile page to focus together with others.',
        ),
      ]);
    }
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: LiquidBackground(
          child: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(children: [
                  if (Navigator.canPop(context)) const BackButton() else const SizedBox(width: 12),
                  Expanded(child: Text('Community', style: Theme.of(context).textTheme.titleLarge)),
                  IconButton(
                    tooltip: 'Load again',
                    onPressed: state.isLoading ? null : notifier.refresh,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ]),
              ),
              if (state.isLoading) const LinearProgressIndicator(minHeight: 2),
              const TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: [Tab(text: 'This week'), Tab(text: 'Rooms'), Tab(text: 'Buddies')],
              ),
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(state.error!, style: const TextStyle(color: AppTheme.error)),
                ),
              const Expanded(child: TabBarView(children: [_Board(), _Rooms(), _Buddies()])),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => CircleAvatar(
        backgroundColor: AppTheme.surfaceTint,
        // Older profiles hold a picture address here.
        child: Text(text.isEmpty || text.length > 8 ? '🛡️' : text, style: const TextStyle(fontSize: 20)),
      );
}

class _Page extends StatelessWidget {
  const _Page(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => children[i],
      );
}

class _Board extends ConsumerWidget {
  const _Board();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(communityProvider.select((s) => s.leaderboard));
    final shared = ref.watch(appSettingsProvider.select((s) => s.shareOnLeaderboard));
    final me = ref.read(communitySupabaseServiceProvider).currentUserId;
    return _Page([
      PanelGroup(children: [
        SettingSwitch(
          icon: Icons.visibility_rounded,
          title: 'Show me here',
          subtitle: 'Others then see your name, emblem, level and focus minutes of the week. Never your recovery.',
          value: shared,
          onChanged: (on) async {
            await ref.read(appSettingsProvider.notifier).set('share_on_leaderboard', on);
            await ref.read(communityProvider.notifier).refresh();
          },
        ),
      ]),
      if (board.isEmpty)
        const EmptyState(
          icon: Icons.leaderboard_rounded,
          title: 'Nobody here yet',
          message: 'People appear once they choose to be shown and finish a focus session.',
        )
      else
        PanelGroup(title: 'Focus in the last seven days', children: [
          for (final (index, user) in board.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                SizedBox(width: 30, child: Text('${index + 1}', style: Theme.of(context).textTheme.titleMedium)),
                _Avatar(user.avatarUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(user.userId == me ? '${user.username} (you)' : user.username,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('Level ${user.level}', style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
                Text(duration(user.focusMinutes), style: Theme.of(context).textTheme.titleSmall),
              ]),
            ),
        ]),
    ]);
  }
}

class _Rooms extends ConsumerWidget {
  const _Rooms();

  Future<void> _join(BuildContext context, WidgetRef ref, String room) async {
    final minutes = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(title: const Text('How long do you stay?'), children: [
        for (final minutes in const [25, 50, 90, 120])
          SimpleDialogOption(onPressed: () => Navigator.pop(context, minutes), child: Text(duration(minutes))),
      ]),
    );
    if (minutes == null) return;
    final ok = await ref.read(communityProvider.notifier).joinStudyRoom(room, minutes);
    if (!ok && context.mounted) showNote(context, 'The room could not be joined. Check your connection.', isError: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider);
    if (state.roomName case final room?) {
      return _Page([
        PanelGroup(
          title: room,
          hint: 'You leave by yourself when your time is over.',
          children: [
            OutlinedButton(
              onPressed: ref.read(communityProvider.notifier).leaveStudyRoom,
              child: const Text('Leave the room'),
            ),
            const SizedBox(height: 6),
          ],
        ),
        PanelGroup(title: 'Here now: ${state.roomUsers.length}', children: [
          for (final user in state.roomUsers)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                _Avatar('${user['avatar_url'] ?? ''}'),
                const SizedBox(width: 12),
                Expanded(child: Text('${user['username'] ?? 'Guardian'}')),
                Text('Level ${user['level'] ?? 1}', style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
        ]),
      ]);
    }
    return _Page([
      PanelGroup(title: 'Focus together', children: [
        for (final room in _rooms)
          SettingLink(
            icon: room.icon,
            title: room.name,
            subtitle: '${room.text}. ${state.roomCounts[room.name] ?? 0} here now.',
            onTap: () => _join(context, ref, room.name),
          ),
      ]),
    ]);
  }
}

class _Buddies extends ConsumerWidget {
  const _Buddies();

  Future<void> _ask(BuildContext context, WidgetRef ref) async {
    final code = await askText(context, title: 'Add a buddy', label: 'Buddy code', action: 'Ask');
    if (code == null || code.trim().isEmpty) return;
    final answer = await ref.read(communityProvider.notifier).askBuddy(code.trim());
    if (context.mounted) showNote(context, answer);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Buddy buddy) async {
    if (await confirm(context,
        title: 'Remove ${buddy.username}?',
        text: 'You no longer see the focus minutes of each other.',
        action: 'Remove',
        isDanger: true)) {
      await ref.read(communityProvider.notifier).removeBuddy(buddy.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider);
    final notifier = ref.read(communityProvider.notifier);
    List<Buddy> all(BuddyState kind) => state.buddies.where((b) => b.state == kind).toList();
    final now = DateTime.now();
    return _Page([
      PanelGroup(
        title: 'Your code',
        hint: 'Give it to a friend. Buddies see the focus minutes of each other, and nothing else.',
        children: [
          Row(children: [
            Expanded(
              child: SelectableText(state.buddyCode ?? '…', style: Theme.of(context).textTheme.titleLarge),
            ),
            IconButton(
              tooltip: 'Copy the code',
              icon: const Icon(Icons.copy_rounded),
              onPressed: state.buddyCode == null
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: state.buddyCode!));
                      if (context.mounted) showNote(context, 'Copied.');
                    },
            ),
          ]),
          FilledButton(onPressed: () => _ask(context, ref), child: const Text('Add a buddy')),
          const SizedBox(height: 6),
        ],
      ),
      if (all(BuddyState.askedMe).isNotEmpty)
        PanelGroup(title: 'Want to be your buddy', children: [
          for (final buddy in all(BuddyState.askedMe))
            Row(children: [
              _Avatar(buddy.avatar),
              const SizedBox(width: 12),
              Expanded(child: Text(buddy.username)),
              IconButton(tooltip: 'Decline', onPressed: () => notifier.removeBuddy(buddy.id), icon: const Icon(Icons.close_rounded)),
              IconButton(tooltip: 'Accept', onPressed: () => notifier.acceptBuddy(buddy.id), icon: const Icon(Icons.check_rounded)),
            ]),
        ]),
      PanelGroup(title: 'Buddies', children: [
        for (final buddy in all(BuddyState.buddy))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              _Avatar(buddy.avatar),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${buddy.username}, level ${buddy.level}'),
                  Text(
                    '${duration(buddy.minutesToday ?? 0)} today, ${duration(buddy.minutesWeek ?? 0)} this week'
                    '${buddy.studyingUntil?.isAfter(now) ?? false ? ' · in a room now' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ]),
              ),
              IconButton(
                tooltip: 'Cheer on',
                icon: const Icon(Icons.favorite_rounded),
                onPressed: () async {
                  final sent = await notifier.sendNudge(buddy.id);
                  if (sent) await ref.read(gamificationProvider.notifier).rewardOncePerDay('cheer', xp: 5);
                  if (context.mounted) {
                    showNote(context, sent ? '${buddy.username} will see it.' : 'Not sent. Once an hour is enough.',
                        isError: !sent);
                  }
                },
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.person_remove_rounded),
                onPressed: () => _remove(context, ref, buddy),
              ),
            ]),
          ),
        for (final buddy in all(BuddyState.askedByMe))
          SettingLink(
            icon: Icons.hourglass_empty_rounded,
            title: buddy.username,
            subtitle: 'Has not answered yet',
            trailing: IconButton(
              tooltip: 'Withdraw',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => notifier.removeBuddy(buddy.id),
            ),
          ),
        if (state.buddies.every((b) => b.state == BuddyState.askedMe)) const Text('No buddies yet.'),
        const SizedBox(height: 6),
      ]),
    ]);
  }
}

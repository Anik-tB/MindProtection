import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../focus/presentation/viewmodels/focus_timer_notifier.dart';
import '../../../habits/presentation/viewmodels/habit_notifier.dart';
import '../../../recovery/presentation/viewmodels/recovery_notifier.dart';
import '../../../security/presentation/viewmodels/pin_security_provider.dart';
import '../../../theme/presentation/views/theme_customizer_view.dart';
import '../../../wellbeing/presentation/viewmodels/wellbeing_notifier.dart';
import '../../domain/achievements.dart';
import '../viewmodels/gamification_notifier.dart';

final progressProvider = Provider.autoDispose<Progress>((ref) => Progress(
      sessions: ref.watch(focusSessionListProvider).value ?? const [],
      habits: ref.watch(habitListNotifierProvider).value ?? const [],
      logs: ref.watch(wellbeingHistoryProvider).value ?? const [],
      recoveryBest: ref.watch(recoveryNotifierProvider).value?.longestStreakDays ?? 0,
      level: ref.watch(gamificationProvider.select((g) => g.level)),
      waterGoal: ref.watch(appSettingsProvider.select((s) => s.waterGoalLiters)),
      hasPin: ref.watch(pinSecurityProvider.select((p) => p.hasPin)),
      now: DateTime.now(),
    ));

/// Level, daily gift, achievements and what coins can buy.
class AchievementsVaultView extends ConsumerWidget {
  const AchievementsVaultView({super.key});

  static const _freezePrice = 100;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gamificationProvider);
    final notifier = ref.read(gamificationProvider.notifier);
    final progress = ref.watch(progressProvider);
    final text = Theme.of(context).textTheme;
    final target = game.level * 100;

    return SubPage(title: 'Achievements', children: [
      PanelGroup(title: 'Level ${game.level}', action: Text('${game.coins} coins'), children: [
        LinearProgressIndicator(
          value: (game.xp / target).clamp(0.0, 1.0),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: AppTheme.surfaceTint,
        ),
        const SizedBox(height: 8),
        Text('${game.xp} of $target XP to level ${game.level + 1}', style: text.bodyMedium),
        const SizedBox(height: 8),
        if (notifier.canClaimDailyCheckIn())
          FilledButton.icon(
            onPressed: () async {
              final gift = await notifier.claimDailyCheckIn();
              AppHaptics.heavyImpact();
              if (context.mounted) showNote(context, '+${gift['xp']} XP and +${gift['coins']} coins. See you tomorrow.');
            },
            icon: const Icon(Icons.card_giftcard_rounded),
            label: const Text('Take the gift of today'),
          ),
        const SizedBox(height: 6),
      ]),
      PanelGroup(title: 'Use your coins', children: [
        SettingLink(
          icon: Icons.ac_unit_rounded,
          title: 'Streak freeze, $_freezePrice coins',
          subtitle: 'Saves your focus and habit streak on one missed day. '
              'You have ${game.streakFreezes} of ${Gamification.maxFreezes}.',
          onTap: () async {
            if (game.streakFreezes >= Gamification.maxFreezes) {
              showNote(context, 'You cannot keep more than ${Gamification.maxFreezes}.', isError: true);
              return;
            }
            final bought = await notifier.buyFreeze(_freezePrice);
            if (context.mounted) {
              showNote(context, bought ? 'You have one more freeze.' : 'You need ${_freezePrice - game.coins} more coins.',
                  isError: !bought);
            }
          },
        ),
        SettingLink(
          icon: Icons.palette_rounded,
          title: 'Colours',
          subtitle: 'Palettes for the whole app',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ThemeCustomizerView())),
        ),
      ]),
      PanelGroup(
        title: 'Achievements',
        action: Text('${kAchievements.where((a) => a.isReached(progress)).length} of ${kAchievements.length}'),
        children: [
          for (final a in kAchievements)
            () {
              final reached = a.isReached(progress);
              final claimed = game.claimedAchievementIds.contains(a.id);
              final count = a.count(progress).clamp(0, a.goal);
              return SettingLink(
                icon: a.icon,
                color: reached ? AppTheme.primary : AppTheme.textDisabled,
                title: a.title,
                subtitle: reached ? a.text : '${a.text} ($count of ${a.goal})',
                trailing: claimed
                    ? Icon(Icons.check_circle_rounded, color: AppTheme.primary, semanticLabel: 'Done')
                    : reached
                        ? FilledButton(
                            onPressed: () async {
                              if (await notifier.claimAchievementReward(a.id, a.xp, a.coins) && context.mounted) {
                                AppHaptics.heavyImpact();
                                showNote(context, '${a.title}: +${a.xp} XP and +${a.coins} coins');
                              }
                            },
                            child: Text('+${a.xp} XP'),
                          )
                        : const SizedBox.shrink(),
              );
            }(),
        ],
      ),
    ]);
  }
}

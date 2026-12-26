import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../focus/presentation/viewmodels/focus_timer_notifier.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../../recovery/presentation/viewmodels/recovery_notifier.dart';
import '../../../wellbeing/presentation/viewmodels/wellbeing_notifier.dart';
import '../../../gamification/presentation/views/achievements_vault_view.dart';
import '../../../blocking/data/models/block_policy.dart';
import '../../../blocking/presentation/viewmodels/app_blocker_notifier.dart';
import '../../../blocking/presentation/views/app_blocker_view.dart';
import '../../../habits/presentation/viewmodels/habit_notifier.dart';
import '../../domain/progress_stats.dart';
import '../../../ai_coach/presentation/viewmodels/smart_insights_provider.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../notifications/presentation/viewmodels/notification_notifier.dart';
import '../../../notifications/presentation/views/notifications_reminders_view.dart';
import '../../../auth/presentation/views/profile_account_view.dart';
import 'analytics_view.dart';
import '../../../ai_coach/presentation/views/ai_coach_chat_view.dart';
import '../../../ai_coach/presentation/views/ai_smart_insights_card.dart';
import '../../../community/presentation/views/community_hub_view.dart';
import '../../../../core/ui/smooth_page_route.dart';
import '../../../../core/ui/mind_protection_logo.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(gamificationProvider);
    final recoveryState = ref.watch(recoveryNotifierProvider);
    final settings = ref.watch(appSettingsProvider);
    final stats7 = ProgressStats(
      sessions: ref.watch(focusSessionListProvider).value ?? const [],
      habits: ref.watch(habitListNotifierProvider).value ?? const [],
      now: DateTime.now(),
    );
    final waterIntake = ref.watch(todayWellbeingLogProvider).value?.waterIntakeLiters ?? 0.0;
    final streakDays = recoveryState.value?.currentStreakDays ?? 0;
    final guards = _countGuards(ref.watch(blockPolicyProvider));
    final canBlock = ref.watch(blockerRightsProvider).value?.accessibility ?? false;
    final (statusText, statusColor) = switch ((guards, canBlock)) {
      (0, _) => ('No guard is switched on.', AppTheme.textHint),
      (_, false) => ('Guards are set, but Android does not allow blocking yet.', AppTheme.warning),
      _ => ('$guards ${guards == 1 ? 'guard is' : 'guards are'} active.', AppTheme.primary),
    };

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left Profile Badge
                        GestureDetector(
                          onTap: () {
                            AppHaptics.lightImpact();
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                page: const ProfileAccountView(),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppTheme.primary.withValues(
                                      alpha: 0.25,
                                    ),
                                    width: 1.2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: settings.avatar == '🛡️'
                                      ? const MindProtectionLogo(
                                          size: 38,
                                          showGlow: false,
                                        )
                                      : Center(
                                          child: Text(
                                            settings.avatar,
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    settings.name,
                                    style: GoogleFonts.outfit(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  Text(
                                    'Level ${stats.level}',
                                    style: GoogleFonts.inter(
                                      color: AppTheme.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Right Action Buttons
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            _AiCoachButton(),
                            SizedBox(width: 8),
                            _CommunityButton(),
                            SizedBox(width: 8),
                            _NotificationBellButton(),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Greeting Header Title
                    Text(
                      _greetingTitle(),
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Protection status subtitle
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            statusText,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _GuardianProgressCard(
                      level: stats.level,
                      xp: stats.xp,
                      coins: stats.coins,
                      streakDays: streakDays,
                    ),
                    const SizedBox(height: 14),
                    LiquidGlassPanel(
                      padding: const EdgeInsets.all(4),
                      radius: 18,
                      shadows: const [],
                      child: TabBar(
                        indicatorSize: TabBarIndicatorSize.tab,
                        onTap: (_) => AppHaptics.selectionClick(),
                        tabs: const [
                          Tab(text: 'Today'),
                          Tab(text: 'Analytics'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _TodayTab(
                      stats: stats7,
                      focusGoal: settings.focusGoalMinutes,
                      waterIntake: waterIntake,
                      waterGoal: settings.waterGoalLiters,
                      streakDays: streakDays,
                      statusText: statusText,
                      statusColor: statusColor,
                      isSecure: guards > 0 && canBlock,
                    ),
                    const AnalyticsView(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static int _countGuards(BlockPolicy p) =>
      (p.adultFilter ? 1 : 0) +
      (p.shortsFilter ? 1 : 0) +
      (p.always.isNotEmpty ? 1 : 0) +
      (p.blockedSites.isNotEmpty ? 1 : 0) +
      (p.limits.isNotEmpty ? 1 : 0) +
      p.schedules.where((s) => s.enabled).length;

  String _greetingTitle() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning 👋';
    if (hour < 17) return 'Good afternoon 👋';
    return 'Good evening 👋';
  }
}

class _GuardianProgressCard extends StatefulWidget {
  final int level;
  final int xp;
  final int coins;
  final int streakDays;

  const _GuardianProgressCard({
    required this.level,
    required this.xp,
    required this.coins,
    required this.streakDays,
  });

  @override
  State<_GuardianProgressCard> createState() => _GuardianProgressCardState();
}

class _GuardianProgressCardState extends State<_GuardianProgressCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final targetXp = (widget.level * 100).clamp(100, 100000);
    final progress = (widget.xp / targetXp).clamp(0.0, 1.0);

    return LiquidGlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      radius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              AppHaptics.selectionClick();
              setState(() => _isExpanded = !_isExpanded);
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Circular Level Indicator with Glowing Ring
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primary],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lv.',
                            style: GoogleFonts.outfit(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            '${widget.level}',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textPrimary,
                              height: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Guardian Status Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Your progress',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: GoogleFonts.outfit(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Glowing XP bar
                      Container(
                        height: 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.15),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppTheme.surfaceRaised,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                // Rotating Dropdown Arrow
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOutBack,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceRaised,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.border.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.textSecondary,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Expandable details block (XP text + status pills)
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                Text(
                  '${widget.xp} / $targetXp XP to next level',
                  style: GoogleFonts.inter(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Divider(
                  color: AppTheme.border.withValues(alpha: 0.25),
                  height: 1,
                  thickness: 0.8,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusPill(
                      label: '${widget.coins} Coins',
                      icon: Icons.monetization_on_rounded,
                      color: AppTheme.accent,
                    ),
                    StatusPill(
                      label: '${widget.streakDays} Days Streak',
                      icon: Icons.local_fire_department_rounded,
                      color: AppTheme.error,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.surfaceRaised,
                      foregroundColor: AppTheme.primary,
                      elevation: 0,
                      side: BorderSide(
                        color: AppTheme.border.withValues(alpha: 0.4),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      AppHaptics.mediumImpact();
                      Navigator.push(context, SmoothPageRoute(page: const AchievementsVaultView()));
                    },
                    icon: const Icon(Icons.workspace_premium_rounded, size: 16),
                    label: Text(
                      'Achievements and rewards',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

class _ModernStatTile extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final double progress;
  final Widget? extra;

  const _ModernStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.progress,
    this.subtitle,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final extraWidget = extra;
    return LiquidGlassPanel(
      padding: const EdgeInsets.all(14),
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              if (extraWidget != null)
                Flexible(
                  child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: extraWidget),
                ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: AppTheme.textHint,
              ),
            ),
          ],
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: AppTheme.surfaceRaised,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayTab extends StatelessWidget {
  final ProgressStats stats;
  final int focusGoal;
  final double waterIntake;
  final double waterGoal;
  final int streakDays;
  final String statusText;
  final Color statusColor;
  final bool isSecure;

  const _TodayTab({
    required this.stats,
    required this.focusGoal,
    required this.waterIntake,
    required this.waterGoal,
    required this.streakDays,
    required this.statusText,
    required this.statusColor,
    required this.isSecure,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = stats.minutesToday;
    final yesterday = stats.minutesOn(1);
    final score = stats.focusScore(focusGoal);
    final next = nextMilestone(streakDays);
    Widget small(String text, Color color) =>
        Text(text, style: GoogleFonts.inter(fontSize: 11, color: color, fontWeight: FontWeight.w700));
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 145),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: 'Today'),
          const SizedBox(height: 12),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              // Grows with the text size that is set on the phone.
              mainAxisExtent: 78 + MediaQuery.textScalerOf(context).scale(74),
            ),
            children: [
              _ModernStatTile(
                label: 'Focus time',
                value: duration(minutes),
                subtitle: 'Goal: ${duration(focusGoal)}',
                icon: Icons.timer_rounded,
                color: AppTheme.primary,
                progress: (minutes / focusGoal).clamp(0.0, 1.0),
                extra: yesterday == 0 ? null : small('Yesterday $yesterday', AppTheme.primary),
              ),
              _ModernStatTile(
                label: 'Focus score',
                value: '$score',
                subtitle: 'Focus goal and habits',
                icon: Icons.psychology_rounded,
                color: AppTheme.secondary,
                progress: score / 100,
                extra: small('of 100', AppTheme.secondary),
              ),
              _ModernStatTile(
                label: 'Water',
                value: '${waterIntake.toStringAsFixed(1)} l',
                subtitle: 'Goal: ${waterGoal.toStringAsFixed(1)} l',
                icon: Icons.water_drop_rounded,
                color: AppTheme.info,
                progress: (waterIntake / waterGoal).clamp(0.0, 1.0),
                extra: small('${(waterIntake / waterGoal * 100).round()}%', AppTheme.info),
              ),
              _ModernStatTile(
                label: 'Recovery',
                value: '$streakDays ${streakDays == 1 ? 'day' : 'days'}',
                subtitle: 'Next: $next days',
                icon: Icons.local_fire_department_rounded,
                color: AppTheme.accent,
                progress: (streakDays / next).clamp(0.0, 1.0),
              ),
            ],
          ),
          const SizedBox(height: 22),
          AiSmartInsightsCard(
            onAskCoachTap: () => Navigator.push(context, SmoothPageRoute(page: const AiCoachChatView())),
          ),
          const SizedBox(height: 22),
          PanelGroup(children: [
            SettingLink(
              icon: isSecure ? Icons.verified_user_rounded : Icons.shield_outlined,
              color: statusColor,
              title: 'Guards',
              subtitle: statusText,
              onTap: () => Navigator.push(context, SmoothPageRoute(page: const AppBlockerView())),
            ),
          ]),
        ],
      ),
    );
  }
}

class _NotificationBellButton extends ConsumerWidget {
  const _NotificationBellButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationNotifierProvider);
    final count = notifState.value?.vaultItems.length ?? 0;

    return GestureDetector(
      onTap: () {
        AppHaptics.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const NotificationsRemindersView(),
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderAccent),
            ),
            child: Icon(
              Icons.notifications_rounded,
              color: AppTheme.primary,
              size: 20,
            ),
          ),
          if (count > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.error,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.surfaceCard, width: 1.5),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AiCoachButton extends ConsumerWidget {
  const _AiCoachButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        AppHaptics.lightImpact();
        Navigator.push(
          context,
          SmoothPageRoute(page: const AiCoachChatView()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderAccent),
        ),
        child: Icon(
          Icons.psychology_rounded,
          color: AppTheme.primary,
          size: 20,
        ),
      ),
    );
  }
}

class _CommunityButton extends StatelessWidget {
  const _CommunityButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AppHaptics.lightImpact();
        Navigator.push(
          context,
          SmoothPageRoute(page: const CommunityHubView()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderAccent),
        ),
        child: Icon(
          Icons.people_alt_rounded,
          color: AppTheme.primary,
          size: 20,
        ),
      ),
    );
  }
}

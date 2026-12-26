import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../../../gamification/presentation/views/achievements_vault_view.dart';
import '../../data/models/habit_model.dart';
import '../viewmodels/habit_notifier.dart';
import 'habit_contribution_heatmap_card.dart';

class HabitTrackerView extends ConsumerStatefulWidget {
  const HabitTrackerView({super.key});

  @override
  ConsumerState<HabitTrackerView> createState() => _HabitTrackerViewState();
}

class _HabitTrackerViewState extends ConsumerState<HabitTrackerView> {
  bool _isCompletedToday(HabitModel habit) {
    if (habit.lastCompleted == null) return false;
    final now = DateTime.now();
    final last = habit.lastCompleted!;
    return last.year == now.year && last.month == now.month && last.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(habitListNotifierProvider);
    final stats = ref.watch(gamificationProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 145),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPageHeader(
                title: 'Habits',
                subtitle: 'Small steps, again and again.',
                icon: Icons.spa_rounded,
                trailing: StatusPill(
                  label: '${stats.coins} coins',
                  icon: Icons.monetization_on_rounded,
                  color: AppTheme.accent,
                ),
              ),
              const SizedBox(height: 18),
              _ProtectorCard(stats: stats),
              const SizedBox(height: 18),
              HabitContributionHeatmapCard(habits: habitsAsync.value ?? []),
              const SizedBox(height: 22),
              SectionTitle(
                title: 'My habits',
                action: TextButton.icon(
                  onPressed: () => showHabitSheet(context, ref),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add'),
                ),
              ),
              const SizedBox(height: 12),
              habitsAsync.when(
                data: (habits) {
                  if (habits.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: EmptyState(
                        icon: Icons.spa_outlined,
                        title: 'No habits yet',
                        message: 'Start with one repeatable action for today.',
                      ),
                    );
                  }

                  return Column(
                    children: habits.map((habit) {
                      return _HabitCard(
                        habit: habit,
                        doneToday: _isCompletedToday(habit),
                      );
                    }).toList(),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, stack) => Center(
                  child: Text(
                    'Error: $err',
                    style: TextStyle(color: AppTheme.error),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProtectorCard extends StatelessWidget {
  final dynamic stats;

  const _ProtectorCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final targetXp = (stats.level * 100).clamp(100, 100000);
    final progress = (stats.xp / targetXp).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: () {
        AppHaptics.mediumImpact();
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsVaultView()));
      },
      child: LiquidGlassPanel(
        padding: const EdgeInsets.all(18),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: 'Level ${stats.level}',
                icon: Icons.workspace_premium_rounded,
                color: AppTheme.primary,
                filled: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Progress', style: Theme.of(context).textTheme.titleLarge),
              ),
              Text(
                '${stats.xp} / $targetXp XP',
                style: GoogleFonts.inter(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.border,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                label: 'Focus ${stats.focusStreak}d',
                icon: Icons.timer_rounded,
                color: AppTheme.secondary,
              ),
              StatusPill(
                label: 'Habit ${stats.habitStreak}d',
                icon: Icons.spa_rounded,
                color: AppTheme.primary,
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }
}

class _HabitCard extends ConsumerWidget {
  final HabitModel habit;
  final bool doneToday;

  const _HabitCard({
    required this.habit,
    required this.doneToday,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LiquidGlassPanel(
        padding: const EdgeInsets.all(14),
        borderColor: doneToday ? AppTheme.borderAccent : null,
        tint: doneToday ? AppTheme.primaryLight : null,
        child: Row(
          children: [
            Tooltip(
              message: doneToday ? 'Take back' : 'Done today',
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _toggle(context, ref),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: doneToday ? AppTheme.primaryGradient : null,
                    color: doneToday ? null : AppTheme.surfaceRaised,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: doneToday ? AppTheme.primary : AppTheme.border,
                      width: 1.4,
                    ),
                    boxShadow: doneToday ? AppTheme.primaryGlow : null,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    color: doneToday ? AppTheme.onPrimary : AppTheme.textHint,
                    size: 25,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          decoration: doneToday ? TextDecoration.lineThrough : null,
                          color: doneToday ? AppTheme.textSecondary : AppTheme.textPrimary,
                        ),
                  ),
                  if (habit.description != null && habit.description!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      habit.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusPill(
                        label: '${habit.currentStreak} ${(habit.timesPerWeek ?? 7) == 7 ? 'days' : 'weeks'}',
                        icon: Icons.local_fire_department_rounded,
                        color: AppTheme.error,
                      ),
                      StatusPill(
                        label: 'best ${habit.longestStreak}',
                        icon: Icons.emoji_events_rounded,
                        color: AppTheme.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _WeeklyHeatmapStrip(
                    history: habit.completionHistory ?? [],
                    onDay: (day) => _toggle(context, ref, day),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            PopupMenuButton<bool>(
              tooltip: 'Edit or delete',
              icon: Icon(Icons.more_vert_rounded, color: AppTheme.textHint),
              itemBuilder: (_) => const [
                PopupMenuItem(value: true, child: Text('Edit')),
                PopupMenuItem(value: false, child: Text('Delete')),
              ],
              onSelected: (isEdit) async {
                if (isEdit) return showHabitSheet(context, ref, habit);
                if (await confirm(context,
                    title: 'Delete "${habit.title}"?',
                    text: 'Its history is deleted, too.',
                    action: 'Delete',
                    isDanger: true)) {
                  await ref.read(habitListNotifierProvider.notifier).deleteHabit(habit.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, [DateTime? day]) async {
    AppHaptics.mediumImpact();
    final result = await ref.read(habitListNotifierProvider.notifier).toggleDay(habit.id, day);
    if (result == null || !result.rewarded || !context.mounted) return;
    AppHaptics.heavyImpact();
    if (const [3, 7, 14, 30, 60, 100].contains(result.streak)) {
      _showMilestonePopup(context, habit.title, result.streak);
    } else {
      showNote(context, 'Done. +15 XP and +5 coins');
    }
  }

  void _showMilestonePopup(BuildContext context, String habitTitle, int streak) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            LiquidIconBadge(
              icon: Icons.local_fire_department_rounded,
              color: AppTheme.error,
              size: 44,
              iconSize: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text('A new mark', style: Theme.of(ctx).textTheme.titleLarge),
            ),
          ],
        ),
        content: Text(
          '$streak times in a row: "$habitTitle". You earned ${streak * 5} extra XP and ${streak * 2} extra coins.',
          style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Keep Going', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsVaultView()));
            },
            icon: const Icon(Icons.emoji_events_rounded, size: 18),
            label: const Text('Achievements'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: AppTheme.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyHeatmapStrip extends StatelessWidget {
  final List<DateTime> history;

  /// A forgotten day can be ticked later.
  final ValueChanged<DateTime> onDay;

  const _WeeklyHeatmapStrip({required this.history, required this.onDay});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List.generate(7, (i) => DateTime(now.year, now.month, now.day - 6 + i));
    final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: days.map((day) {
        final label = labels[day.weekday - 1];
        final isCompleted = history.any((h) =>
            h.year == day.year && h.month == day.month && h.day == day.day);
        final isToday = day.year == today.year &&
            day.month == today.month &&
            day.day == today.day;

        return Expanded(
          child: Semantics(
          button: true,
          label: '${day.day}.${day.month}., ${isCompleted ? 'done' : 'not done'}',
          excludeSemantics: true,
          child: InkResponse(
          onTap: () => onDay(day),
          radius: 24,
          child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                color: isToday ? AppTheme.primary : AppTheme.textHint,
                fontSize: 10,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              constraints: const BoxConstraints(maxWidth: 22),
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? AppTheme.primary
                    : (isToday ? AppTheme.surfaceRaised : Colors.transparent),
                border: Border.all(
                  color: isCompleted
                      ? AppTheme.primaryLight
                      : (isToday ? AppTheme.primary : AppTheme.border),
                  width: isToday ? 1.5 : 1.0,
                ),
                boxShadow: isCompleted ? AppTheme.primaryGlow : null,
              ),
              child: isCompleted
                  ? Icon(Icons.check_rounded, size: 13, color: AppTheme.onPrimary)
                  : null,
            ),
          ],
        ),
        ),
        ),
        );
      }).toList(),
    );
  }
}

Future<void> showHabitSheet(BuildContext context, WidgetRef ref, [HabitModel? habit]) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _HabitSheet(habit: habit),
    );

class _HabitSheet extends ConsumerStatefulWidget {
  const _HabitSheet({this.habit});
  final HabitModel? habit;

  @override
  ConsumerState<_HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends ConsumerState<_HabitSheet> {
  static const _ideas = [
    ('🚫 No phone in the morning', 'No phone in the morning', 'The first 30 minutes without social media'),
    ('💧 Water first', 'A glass of water after waking up', 'Before coffee'),
    ('🚶 Evening walk', '15 minutes of walking', 'Without headphones'),
    ('📖 Read 10 pages', 'Read 10 pages before bed', 'Instead of the phone'),
  ];

  late final _title = TextEditingController(text: widget.habit?.title);
  late final _text = TextEditingController(text: widget.habit?.description);
  late int _times = widget.habit?.timesPerWeek ?? 7;
  late int? _reminder = widget.habit?.reminderMinute;

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final text = _text.text.trim().isEmpty ? null : _text.text.trim();
    final notifier = ref.read(habitListNotifierProvider.notifier);
    if (widget.habit case final habit?) {
      await notifier.saveHabit(habit
        ..title = title
        ..description = text
        ..timesPerWeek = _times
        ..reminderMinute = _reminder);
    } else {
      await notifier.addHabit(title, description: text, timesPerWeek: _times, reminderMinute: _reminder);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Text(widget.habit == null ? 'New habit' : 'Edit habit', style: Theme.of(context).textTheme.titleLarge),
          if (widget.habit == null) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final (label, title, text) in _ideas)
                ActionChip(
                  label: Text(label),
                  onPressed: () {
                    _title.text = title;
                    _text.text = text;
                  },
                ),
            ]),
          ],
          const SizedBox(height: 14),
          TextField(controller: _title, maxLength: 80, decoration: const InputDecoration(labelText: 'Habit')),
          TextField(controller: _text, maxLength: 200, decoration: const InputDecoration(labelText: 'Why, or how (optional)')),
          Text(_times == 7 ? 'Every day' : '$_times ${_times == 1 ? 'time' : 'times'} a week'),
          Slider(
            value: _times.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            label: '$_times',
            onChanged: (v) => setState(() => _times = v.round()),
          ),
          SettingSwitch(
            icon: Icons.notifications_rounded,
            title: 'Remind me',
            subtitle: _reminder == null ? null : 'Every day at ${clock(_reminder!)}',
            value: _reminder != null,
            onChanged: (on) async {
              if (!on) return setState(() => _reminder = null);
              final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 18, minute: 0));
              if (time != null && mounted) setState(() => _reminder = time.hour * 60 + time.minute);
            },
          ),
          const SizedBox(height: 14),
          GradientActionButton(label: 'Save', icon: Icons.check_rounded, onPressed: _save),
        ]),
      );
}

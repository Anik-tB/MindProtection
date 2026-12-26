import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../security/presentation/pin_gate.dart';
import '../../data/models/block_policy.dart';
import '../viewmodels/app_blocker_notifier.dart';
import 'app_picker_view.dart';

const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String describeDays(Set<int> days) {
  if (days.length == 7) return 'every day';
  if (days.length == 5 && !days.contains(6) && !days.contains(7)) return 'Monday to Friday';
  if (days.length == 2 && days.containsAll({6, 7})) return 'at the weekend';
  return (days.toList()..sort()).map((d) => _dayNames[d - 1]).join(', ');
}

class ScheduledBlockingRulesView extends ConsumerWidget {
  const ScheduledBlockingRulesView({super.key});

  static BlockPolicy _put(BlockPolicy p, BlockSchedule rule) => p.copyWith(schedules: [
        for (final s in p.schedules)
          if (s.id != rule.id) s else rule,
        if (!p.schedules.any((s) => s.id == rule.id)) rule,
      ]);

  Future<void> _edit(BuildContext context, WidgetRef ref, BlockSchedule rule) async {
    final next = await Navigator.push<BlockSchedule>(
        context, MaterialPageRoute(builder: (_) => ScheduleEditor(rule: rule)));
    if (next != null && context.mounted) await changePolicy(context, ref, (p) => _put(p, next));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(blockPolicyProvider.select((p) => p.schedules));
    final now = DateTime.now();
    BlockSchedule fresh(String title, int start, int end, Set<int> days) => BlockSchedule(
        id: const Uuid().v4(), title: title, start: start, end: end, days: days, packages: kDefaultFocusApps);

    return SubPage(title: 'Schedules', children: [
      if (rules.isEmpty)
        const EmptyState(
          icon: Icons.calendar_month_rounded,
          title: 'No schedules yet',
          message: 'Choose times at which apps close by themselves, also when MindProtection is not open.',
        ),
      for (final rule in rules)
        PanelGroup(children: [
          SettingSwitch(
            icon: rule.isRunning(now) ? Icons.lock_clock_rounded : Icons.schedule_rounded,
            title: rule.title,
            subtitle: '${clock(rule.start)}–${clock(rule.end)}, ${describeDays(rule.days)}. '
                '${rule.packages.length} ${rule.packages.length == 1 ? 'app' : 'apps'}.'
                '${rule.isRunning(now) ? ' Running now.' : ''}',
            value: rule.enabled,
            onChanged: (on) => changePolicy(context, ref, (p) => _put(p, rule.copyWith(enabled: on))),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: () => _edit(context, ref, rule), child: const Text('Edit')),
            TextButton(
              onPressed: () => changePolicy(context, ref,
                  (p) => p.copyWith(schedules: p.schedules.where((s) => s.id != rule.id).toList())),
              child: const Text('Delete', style: TextStyle(color: AppTheme.error)),
            ),
          ]),
        ]),
      PanelGroup(title: 'Add a schedule', children: [
        SettingLink(
          icon: Icons.nightlight_round,
          title: 'Night',
          subtitle: '22:30–06:30, every day',
          onTap: () => _edit(context, ref, fresh('Night', 22 * 60 + 30, 6 * 60 + 30, {1, 2, 3, 4, 5, 6, 7})),
        ),
        SettingLink(
          icon: Icons.school_rounded,
          title: 'School or work',
          subtitle: '09:00–17:00, Monday to Friday',
          onTap: () => _edit(context, ref, fresh('School or work', 9 * 60, 17 * 60, {1, 2, 3, 4, 5})),
        ),
        SettingLink(
          icon: Icons.add_rounded,
          title: 'Own times',
          onTap: () => _edit(context, ref, fresh('My schedule', 18 * 60, 20 * 60, {1, 2, 3, 4, 5, 6, 7})),
        ),
      ]),
    ]);
  }
}

class ScheduleEditor extends StatefulWidget {
  const ScheduleEditor({super.key, required this.rule});
  final BlockSchedule rule;

  @override
  State<ScheduleEditor> createState() => _ScheduleEditorState();
}

class _ScheduleEditorState extends State<ScheduleEditor> {
  late final _title = TextEditingController(text: widget.rule.title);
  late int _start = widget.rule.start, _end = widget.rule.end;
  late final _days = {...widget.rule.days};
  late Set<String> _apps = widget.rule.packages;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<int?> _pickTime(int now) async {
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay(hour: now ~/ 60 % 24, minute: now % 60));
    return time == null ? null : time.hour * 60 + time.minute;
  }

  String? get _problem {
    if (_start == _end) return 'Start and end are the same.';
    if (_days.isEmpty) return 'Choose at least one day.';
    if (_apps.isEmpty) return 'Choose at least one app.';
    return null;
  }

  @override
  Widget build(BuildContext context) => SubPage(
        title: 'Schedule',
        bottom: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (_problem != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_problem!)),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: _problem != null
                  ? null
                  : () => Navigator.pop(
                      context,
                      BlockSchedule(
                        id: widget.rule.id,
                        title: _title.text.trim().isEmpty ? 'Schedule' : _title.text.trim(),
                        start: _start,
                        end: _end,
                        days: _days,
                        packages: _apps,
                        enabled: widget.rule.enabled,
                      )),
              child: const Text('Save'),
            ),
          ]),
        ),
        children: [
          TextField(controller: _title, maxLength: 40, decoration: const InputDecoration(labelText: 'Name')),
          PanelGroup(children: [
            SettingLink(
              icon: Icons.play_arrow_rounded,
              title: 'From',
              trailing: Text(clock(_start), style: Theme.of(context).textTheme.titleMedium),
              onTap: () async {
                final time = await _pickTime(_start);
                if (time != null && mounted) setState(() => _start = time);
              },
            ),
            SettingLink(
              icon: Icons.stop_rounded,
              title: 'To',
              subtitle: _end < _start ? 'On the next morning' : null,
              trailing: Text(clock(_end), style: Theme.of(context).textTheme.titleMedium),
              onTap: () async {
                final time = await _pickTime(_end);
                if (time != null && mounted) setState(() => _end = time);
              },
            ),
          ]),
          PanelGroup(title: 'Days on which it starts', children: [
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (var day = 1; day <= 7; day++)
                FilterChip(
                  label: Text(_dayNames[day - 1]),
                  selected: _days.contains(day),
                  onSelected: (on) => setState(() => on ? _days.add(day) : _days.remove(day)),
                ),
            ]),
          ]),
          PanelGroup(children: [
            SettingLink(
              icon: Icons.apps_rounded,
              title: 'Apps',
              subtitle: '${_apps.length} chosen',
              onTap: () async {
                final apps = await pickApps(context, title: 'Apps', chosen: _apps);
                if (apps != null && mounted) setState(() => _apps = apps);
              },
            ),
          ]),
        ],
      );
}

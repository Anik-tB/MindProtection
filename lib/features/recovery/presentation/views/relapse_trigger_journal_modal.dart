import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/page_kit.dart';
import '../viewmodels/recovery_notifier.dart';

const kTriggers = ['Boredom', 'Stress', 'Late night', 'Social media', 'Loneliness', 'Tiredness', 'Argument'];
const _feelings = ['Overwhelmed', 'Restless', 'Anxious', 'Sad', 'Angry', 'Tired', 'Calm'];

/// The page for writing down an urge that was resisted, or a relapse.
class RecoveryJournalView extends ConsumerStatefulWidget {
  const RecoveryJournalView({super.key, required this.isRelapse});
  final bool isRelapse;

  @override
  ConsumerState<RecoveryJournalView> createState() => _RecoveryJournalViewState();
}

class _RecoveryJournalViewState extends ConsumerState<RecoveryJournalView> {
  final _trigger = TextEditingController();
  final _note = TextEditingController();
  final _plan = TextEditingController();
  double _intensity = 5;
  String? _feeling;
  bool _saving = false;

  @override
  void dispose() {
    _trigger.dispose();
    _note.dispose();
    _plan.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_trigger.text.trim().isEmpty) {
      showNote(context, 'Please choose or write what caused it.', isError: true);
      return;
    }
    setState(() => _saving = true);
    final notifier = ref.read(recoveryNotifierProvider.notifier);
    String message;
    if (widget.isRelapse) {
      await notifier.reportRelapse(_trigger.text,
          intensity: _intensity.round(), feeling: _feeling, note: _note.text, plan: _plan.text);
      message = 'Written down. Your new start is now, and your best streak stays.';
    } else {
      final earned = await notifier.reportUrge(_trigger.text,
          intensity: _intensity.round(), feeling: _feeling, note: _note.text);
      message = earned ? 'You resisted. +20 XP' : 'You resisted. Well done.';
    }
    if (!mounted) return;
    showNote(context, message);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SubPage(
        title: widget.isRelapse ? 'Start again' : 'I resisted an urge',
        bottom: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: _saving ? null : _save,
            child: Text(widget.isRelapse ? 'Save and start again' : 'Save'),
          ),
        ),
        children: [
          Text(widget.isRelapse
              ? 'A relapse does not undo the days before it. What you write here helps you next time.'
              : 'Knowing your triggers makes the next urge easier.'),
          PanelGroup(title: 'What caused it?', children: [
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final name in kTriggers)
                ChoiceChip(
                  label: Text(name),
                  selected: _trigger.text == name,
                  onSelected: (_) => setState(() => _trigger.text = name),
                ),
            ]),
            const SizedBox(height: 10),
            TextField(
              controller: _trigger,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Or in your own words'),
            ),
          ]),
          PanelGroup(title: 'How strong was it? ${_intensity.round()} of 10', children: [
            Slider(
              value: _intensity,
              min: 1,
              max: 10,
              divisions: 9,
              label: '${_intensity.round()}',
              onChanged: (v) => setState(() => _intensity = v),
            ),
          ]),
          PanelGroup(title: 'How did you feel?', children: [
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final name in _feelings)
                ChoiceChip(
                  label: Text(name),
                  selected: _feeling == name,
                  onSelected: (on) => setState(() => _feeling = on ? name : null),
                ),
            ]),
          ]),
          TextField(controller: _note, minLines: 2, maxLines: 5, maxLength: 500, decoration: const InputDecoration(labelText: 'Notes (optional)')),
          if (widget.isRelapse)
            TextField(
              controller: _plan,
              minLines: 2,
              maxLines: 5,
              maxLength: 500,
              decoration: const InputDecoration(labelText: 'What will you do next time? (optional)'),
            ),
        ],
      );
}

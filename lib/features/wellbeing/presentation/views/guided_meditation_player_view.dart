import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../blocking/data/services/android_blocking_service.dart';
import '../viewmodels/wellbeing_notifier.dart';

typedef MeditationTrack = ({String title, String text, int minutes, IconData icon, List<String> steps});

/// Written guidance: each step is shown for the same part of the time.
const kMeditations = <MeditationTrack>[
  (
    title: 'Ride out an urge',
    text: 'Watch the urge without following it',
    minutes: 7,
    icon: Icons.waves_rounded,
    steps: [
      'Sit down. Put both feet on the floor. You do not have to do anything about the urge.',
      'Where in your body do you feel it? Chest, stomach, hands? Look at this place with curiosity.',
      'How does it feel? Warm, tight, restless? Name it silently, in one word.',
      'Breathe in to this place, and out from it. The urge may be there.',
      'It rises and falls like a wave. Notice whether it has changed since you began.',
      'If a thought says "just once", greet it and let it pass by.',
      'Feel your feet again. You stayed. What do you want to do next?',
    ],
  ),
  (
    title: 'Body scan',
    text: 'From the feet to the head',
    minutes: 10,
    icon: Icons.accessibility_new_rounded,
    steps: [
      'Lie down or lean back. Let your eyes close between the steps.',
      'Feel your feet: the weight, the warmth, the contact.',
      'Go on to the lower legs and the knees. Let go of what you hold there.',
      'Thighs and hips. Feel how the ground carries you.',
      'Stomach and back. Let the breath move them.',
      'Hands, arms, shoulders. Let the shoulders sink.',
      'Neck, jaw and forehead. Let your teeth part a little.',
      'Feel the whole body, breathing. Move your fingers, then come back.',
    ],
  ),
  (
    title: 'Quiet time',
    text: 'Only sounds, no words',
    minutes: 15,
    icon: Icons.spa_rounded,
    steps: ['Listen, and let thoughts come and go.'],
  ),
];

const _sounds = [
  (id: 'rain', name: 'Rain', icon: Icons.grain_rounded),
  (id: 'waves', name: 'Waves', icon: Icons.waves_rounded),
  (id: 'forest', name: 'Forest', icon: Icons.forest_rounded),
  (id: 'white', name: 'White noise', icon: Icons.blur_on_rounded),
  (id: 'beat', name: 'Low hum', icon: Icons.graphic_eq_rounded),
];

class GuidedMeditationPlayerView extends ConsumerStatefulWidget {
  const GuidedMeditationPlayerView({super.key});

  @override
  ConsumerState<GuidedMeditationPlayerView> createState() => _GuidedMeditationPlayerViewState();
}

class _GuidedMeditationPlayerViewState extends ConsumerState<GuidedMeditationPlayerView> {
  MeditationTrack _track = kMeditations.first;
  final _volumes = {'rain': 0.5, 'waves': 0.0, 'forest': 0.0, 'white': 0.0, 'beat': 0.0};
  final _clock = Stopwatch();
  Timer? _timer;
  bool _hasSound = true;

  int get _total => _track.minutes * 60;
  int get _gone => _clock.elapsed.inSeconds.clamp(0, _total);

  @override
  void dispose() {
    _timer?.cancel();
    BackgroundSound.stop();
    super.dispose();
  }

  Map<String, double> get _heard => {
        for (final MapEntry(:key, :value) in _volumes.entries)
          if (value > 0) key: value,
      };

  Future<void> _sound() async {
    if (!_clock.isRunning) return;
    if (_heard.isEmpty) return BackgroundSound.stop();
    final ok = await BackgroundSound.play(_heard);
    if (mounted && ok != _hasSound) setState(() => _hasSound = ok);
  }

  void _toggle() {
    AppHaptics.mediumImpact();
    if (_clock.isRunning) {
      _clock.stop();
      _timer?.cancel();
      BackgroundSound.stop();
    } else {
      _clock.start();
      _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
        setState(() {});
        if (_gone >= _total) _finish();
      });
      _sound();
    }
    setState(() {});
  }

  /// Ends the session. The full minutes that were done are logged.
  Future<void> _finish() async {
    _timer?.cancel();
    final minutes = _gone ~/ 60;
    setState(() => _clock
      ..stop()
      ..reset());
    await BackgroundSound.stop();
    if (minutes < 1) return;
    AppHaptics.heavyImpact();
    await ref.read(wellbeingNotifierProvider.notifier).logMindfulness(minutes);
    if (mounted) showNote(context, '$minutes calm ${minutes == 1 ? 'minute' : 'minutes'} logged.');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isOpen = _clock.elapsed > Duration.zero;
    final left = _total - _gone;
    final step = _track.steps[(_gone * _track.steps.length ~/ _total).clamp(0, _track.steps.length - 1)];
    return SubPage(title: 'Meditation', children: [
      LiquidGlassPanel(
        child: Column(children: [
          SizedBox.square(
            dimension: 150,
            child: Stack(fit: StackFit.expand, children: [
              CircularProgressIndicator(
                  value: _gone / _total, strokeWidth: 8, strokeCap: StrokeCap.round, backgroundColor: AppTheme.surfaceTint),
              Center(
                child: Text('${(left ~/ 60).toString().padLeft(2, '0')}:${(left % 60).toString().padLeft(2, '0')}',
                    style: text.displayMedium),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Text(_track.title, style: text.titleLarge),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Semantics(
              liveRegion: true,
              child: Text(isOpen ? step : _track.text, textAlign: TextAlign.center, style: text.bodyLarge),
            ),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            FilledButton.icon(
              onPressed: _toggle,
              icon: Icon(_clock.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
              label: Text(_clock.isRunning ? 'Pause' : isOpen ? 'Go on' : 'Start'),
            ),
            if (isOpen) ...[
              const SizedBox(width: 10),
              OutlinedButton(onPressed: _finish, child: const Text('Finish')),
            ],
          ]),
        ]),
      ),
      if (!isOpen)
        PanelGroup(title: 'Choose', children: [
          for (final track in kMeditations)
            SettingLink(
              icon: track.icon,
              title: track.title,
              subtitle: '${track.text}, ${track.minutes} min',
              trailing: track == _track ? Icon(Icons.check_rounded, color: AppTheme.primary, semanticLabel: 'Chosen') : null,
              onTap: () => setState(() => _track = track),
            ),
        ]),
      PanelGroup(
        title: 'Sounds',
        hint: _hasSound ? 'Made on your phone, also without a network.' : 'Sounds only play on Android.',
        children: [
          for (final sound in _sounds)
            Row(children: [
              Icon(sound.icon, size: 20, color: AppTheme.primary),
              const SizedBox(width: 10),
              SizedBox(width: 92, child: Text(sound.name)),
              Expanded(
                child: Slider(
                  value: _volumes[sound.id]!,
                  semanticFormatterCallback: (v) => '${sound.name} ${(v * 100).round()} percent',
                  onChanged: (v) => setState(() => _volumes[sound.id] = v < 0.03 ? 0 : v),
                  onChangeEnd: (_) => _sound(),
                ),
              ),
            ]),
        ],
      ),
    ]);
  }
}

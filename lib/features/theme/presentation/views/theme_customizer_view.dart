import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/page_kit.dart';
import '../../../gamification/presentation/viewmodels/gamification_notifier.dart';
import '../viewmodels/theme_notifier.dart';

class ThemeCustomizerView extends ConsumerWidget {
  const ThemeCustomizerView({super.key});

  Future<void> _choose(BuildContext context, WidgetRef ref, AppPalette palette) async {
    final game = ref.read(gamificationProvider);
    if (palette.price > 0 && !game.ownedRewards.contains('theme:${palette.name}')) {
      if (game.coins < palette.price) {
        showNote(context, 'You need ${palette.price - game.coins} more coins for ${palette.name}.', isError: true);
        return;
      }
      final yes = await confirm(context,
          title: 'Buy ${palette.name}?',
          text: 'It costs ${palette.price} of your ${game.coins} coins and is yours for good.',
          action: 'Buy');
      if (!yes || !await ref.read(gamificationProvider.notifier).buy('theme:${palette.name}', palette.price)) return;
    }
    await ref.read(themeProvider.notifier).choose(palette);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(themeProvider);
    final game = ref.watch(gamificationProvider);
    return SubPage(title: 'Colours', children: [
      PanelGroup(title: 'Palette', hint: 'You have ${game.coins} coins.', children: [
        for (final palette in AppPalette.all)
          SettingLink(
            icon: Icons.palette_rounded,
            color: palette.primary,
            title: palette.name,
            subtitle: palette.description,
            onTap: () => _choose(context, ref, palette),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final color in [palette.primary, palette.secondary, palette.accent])
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              const SizedBox(width: 8),
              SizedBox(
                width: 72,
                child: palette.name == now.name
                    ? Icon(Icons.check_circle_rounded, color: AppTheme.primary, semanticLabel: 'In use')
                    : Text(
                        palette.price == 0
                            ? 'Free'
                            : game.ownedRewards.contains('theme:${palette.name}')
                                ? 'Yours'
                                : '${palette.price} coins',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
              ),
            ]),
          ),
      ]),
      PanelGroup(title: 'Glass', hint: 'Solid panels are easier to read.', children: [
        Slider(
          value: now.glass,
          min: 0.4,
          max: 1,
          semanticFormatterCallback: (v) => '${(v * 100).round()} percent solid',
          onChanged: (value) => ref.read(themeProvider.notifier).setGlass(value),
        ),
      ]),
    ]);
  }
}

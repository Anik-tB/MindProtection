import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';

/// The chosen colours. The whole app is drawn again when they change.
class ThemeNotifier extends StateNotifier<AppPalette> {
  ThemeNotifier(this._prefs) : super(_read(_prefs)) {
    AppTheme.palette = state;
  }

  final SharedPreferences _prefs;
  static const _nameKey = 'theme_palette';
  static const _glassKey = 'theme_glass';

  static AppPalette _read(SharedPreferences prefs) {
    final name = prefs.getString(_nameKey);
    final palette = AppPalette.all.firstWhere((p) => p.name == name, orElse: () => AppPalette.all.first);
    return palette.withGlass((prefs.getDouble(_glassKey) ?? palette.glass).clamp(0.4, 1.0));
  }

  Future<void> choose(AppPalette palette) async {
    _use(palette.withGlass(state.glass));
    await _prefs.setString(_nameKey, palette.name);
  }

  Future<void> setGlass(double value) async {
    _use(state.withGlass(value));
    await _prefs.setDouble(_glassKey, value);
  }

  void _use(AppPalette palette) {
    AppTheme.palette = palette;
    state = palette;
    // The colours are read directly by every widget, so all of them have to build again.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppPalette>(
  (ref) => ThemeNotifier(ref.watch(sharedPreferencesProvider)),
);

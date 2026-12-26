import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// One set of colours. Those with a price are bought with coins.
class AppPalette {
  const AppPalette(this.name, this.description, this.primary, this.secondary, this.accent,
      {this.price = 0, this.glass = 0.73});

  final String name;
  final String description;
  final Color primary;
  final Color secondary;
  final Color accent;
  final int price;

  /// How solid the panels are, 0 to 1.
  final double glass;

  static const all = [
    AppPalette('Amber', 'Warm orange, the colours of the shield', Color(0xFFF39C12), Color(0xFFE67E22), Color(0xFFE0584A)),
    AppPalette('Ocean', 'Calm blue and mint', Color(0xFF35C4F0), Color(0xFF3DE0B0), Color(0xFF7C9BFF)),
    AppPalette('Emerald', 'Fresh green', Color(0xFF2EE6A0), Color(0xFF45C7E8), Color(0xFFB4E04A), price: 150),
    AppPalette('Amethyst', 'Soft violet for the evening', Color(0xFFB3A7FF), Color(0xFFD08BFF), Color(0xFFFF8FC0), price: 200),
    AppPalette('Solar gold', 'Bright gold', Color(0xFFFFC53D), Color(0xFFFFA940), Color(0xFFFFE58F), price: 250),
    AppPalette('Ruby', 'Red and coral', Color(0xFFFF7088), Color(0xFFFF9A8B), Color(0xFFFFC2A1), price: 250),
  ];

  AppPalette withGlass(double value) =>
      AppPalette(name, description, primary, secondary, accent, price: price, glass: value);
}

class AppTheme {
  /// The colours in use. Changed with [ThemeNotifier], which draws the app again.
  static AppPalette palette = AppPalette.all.first;

  static Color _tint(double saturation, double lightness, [double alpha = 1]) =>
      HSLColor.fromAHSL(alpha, HSLColor.fromColor(palette.primary).hue, saturation, lightness).toColor();

  static Color get background => _tint(0.30, 0.045);
  static Color get surfaceSoft => _tint(0.32, 0.065);
  static Color get surfaceCard => _tint(0.32, 0.09, 0.85);
  static Color get surfaceRaised => _tint(0.28, 0.115);
  static Color get surfaceTint => _tint(0.30, 0.15);

  static Color get primary => palette.primary;
  static Color get primarySoft => _tint(0.55, 0.11);
  static Color get primaryLight => primary.withValues(alpha: 0.15);
  static Color get secondary => palette.secondary;
  static Color get secondaryLight => secondary.withValues(alpha: 0.15);
  static Color get accent => palette.accent;
  static Color get info => primary;

  // The meaning of these does not change with the palette.
  static const Color error = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFFB74D);

  static const Color textPrimary = Color(0xFFFFF7F2);
  static Color get textSecondary => _tint(0.25, 0.80);
  static Color get textHint => _tint(0.14, 0.62);
  static Color get textDisabled => _tint(0.14, 0.36);
  static Color get onPrimary => background;

  static Color get border => primary.withValues(alpha: 0.18);
  static Color get borderAccent => primary.withValues(alpha: 0.40);
  static Color get borderViolet => secondary.withValues(alpha: 0.40);
  static Color get glassFill => _tint(0.32, 0.065, palette.glass);
  static Color get glassStroke => primary.withValues(alpha: 0.25);

  static LinearGradient _gradient(List<Color> colors) =>
      LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight);

  static LinearGradient get primaryGradient => _gradient([primary, secondary]);
  static LinearGradient get violetGradient => _gradient([secondary, accent]);
  static LinearGradient get amberGradient => _gradient([accent, primary]);
  static LinearGradient get heroGradient => _gradient([_tint(0.45, 0.11), surfaceSoft, background]);
  static LinearGradient get cardGradient =>
      _gradient([surfaceRaised.withValues(alpha: 0.92), surfaceSoft.withValues(alpha: 0.78)]);
  static LinearGradient get pageGradient => LinearGradient(
        colors: [_tint(0.42, 0.07), background, _tint(0.30, 0.025)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF02040A).withValues(alpha: 0.55),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
        BoxShadow(
          color: primary.withValues(alpha: 0.06),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get primaryGlow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.38),
          blurRadius: 28,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get violetGlow => [
        BoxShadow(
          color: secondary.withValues(alpha: 0.35),
          blurRadius: 28,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get navShadow => [
        BoxShadow(
          color: const Color(0xFF010307).withValues(alpha: 0.75),
          blurRadius: 32,
          offset: const Offset(0, 14),
        ),
      ];

  static ThemeData get lightTheme {
    final baseTextTheme = TextTheme(
      displayLarge: GoogleFonts.outfit(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.08,
      ),
      displayMedium: GoogleFonts.outfit(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.18,
      ),
      displaySmall: GoogleFonts.outfit(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: 0,
      ),
      titleLarge: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleMedium: GoogleFonts.outfit(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      headlineSmall: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: textPrimary,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: textSecondary,
        letterSpacing: 0,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        color: textPrimary,
        height: 1.55,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 13,
        color: textSecondary,
        height: 1.45,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 11,
        color: textHint,
        height: 1.35,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: primary,
        letterSpacing: 0,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        color: textSecondary,
        letterSpacing: 0.6,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
      textTheme: baseTextTheme,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surfaceRaised,
        error: error,
        onError: Colors.white,
        onPrimary: onPrimary,
        onSecondary: onPrimary,
        onSurface: textPrimary,
        surfaceContainerHighest: surfaceTint,
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: borderAccent, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return onPrimary;
          return textHint;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return border;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(onPrimary),
        side: BorderSide(color: borderAccent, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceTint,
        selectedColor: primarySoft,
        disabledColor: border,
        side: BorderSide(color: border),
        labelStyle: GoogleFonts.inter(
          color: textSecondary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        secondaryLabelStyle: GoogleFonts.inter(
          color: primary,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: onPrimary,
        unselectedLabelColor: textSecondary,
        dividerColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: primaryGradient,
        ),
        labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13),
        unselectedLabelStyle:
            GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: GoogleFonts.outfit(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceRaised.withValues(alpha: 0.78),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: error),
        ),
        labelStyle: GoogleFonts.inter(color: textSecondary, fontSize: 14),
        hintStyle: GoogleFonts.inter(color: textHint, fontSize: 14),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: border,
        thumbColor: primary,
        overlayColor: primaryLight,
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: border,
        circularTrackColor: border,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: primary,
        contentTextStyle: GoogleFonts.inter(color: onPrimary, fontWeight: FontWeight.w600),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      iconTheme: IconThemeData(color: textSecondary, size: 22),
    );
  }

  static ThemeData get darkTheme => lightTheme;
}

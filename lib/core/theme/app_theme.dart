import 'package:material_ui/material_ui.dart';

/// Palette sobre : vert profond, or, blanc cassé.
abstract final class AppColors {
  static const green = Color(0xFF14553A);
  static const greenLight = Color(0xFF6FBF97);
  static const gold = Color(0xFFC9A227);
  static const goldLight = Color(0xFFE3C766);
  static const offWhite = Color(0xFFFAF7F0);
  static const night = Color(0xFF0E1512);
  static const aligned = Color(0xFF2E9E5B);
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.green,
          secondary: AppColors.gold,
          onSecondary: Colors.black,
          surface: AppColors.offWhite,
        );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.greenLight,
          secondary: AppColors.goldLight,
          onSecondary: Colors.black,
          surface: AppColors.night,
        );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) => ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    listTileTheme: const ListTileThemeData(minVerticalPadding: 12),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: scheme.secondary.withValues(alpha: 0.35),
    ),
  );
}

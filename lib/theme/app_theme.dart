import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Outfit',
      scaffoldBackgroundColor: AppPalette.sky,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppPalette.sky,
        brightness: Brightness.dark,
        primary: AppPalette.adventure,
        secondary: AppPalette.classic,
      ),
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppPalette.navyCard,
        contentTextStyle:
            const TextStyle(color: Colors.white, fontFamily: 'Outfit'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF1C1236),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Outfit',
      scaffoldBackgroundColor: AppPalette.sky,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppPalette.sky,
        brightness: Brightness.light,
        primary: AppPalette.adventure,
        secondary: AppPalette.classic,
      ),
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppPalette.ink,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}

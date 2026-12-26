import 'package:flutter/material.dart';

class MeqatColors {
  // Brand core
  static const Color primary = Color(0xFF0D6E6E);
  static const Color primaryDark = Color(0xFF094C4C);
  static const Color primaryLight = Color(0xFF14918B);
  static const Color accent = Color(0xFFE0A22E);
  static const Color accentSoft = Color(0xFFFFF4DC);
  static const Color tealMint = Color(0xFF14B8A6);
  static const Color danger = Color(0xFFD94A4A);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color success = Color(0xFF1B8E5A);
  static const Color successSoft = Color(0xFFE8F7EF);
  static const Color info = Color(0xFF2B6CB0);
  static const Color infoSoft = Color(0xFFEBF4FC);

  // Light surfaces
  static const Color lightBg = Color(0xFFF4F7F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEBF1F2);
  static const Color lightBorder = Color(0xFFDCE5E7);
  static const Color lightText = Color(0xFF102227);
  static const Color lightTextMuted = Color(0xFF5A6F76);

  // Dark surfaces
  static const Color darkBg = Color(0xFF0B1417);
  static const Color darkSurface = Color(0xFF132226);
  static const Color darkSurfaceAlt = Color(0xFF1A2E33);
  static const Color darkBorder = Color(0xFF243B42);
  static const Color darkText = Color(0xFFEEF5F6);
  static const Color darkTextMuted = Color(0xFF93AAB1);
}

class MeqatTheme {
  static const String fontFamily = 'IBMPlexSansArabic';

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: MeqatColors.primary,
      brightness: Brightness.light,
      primary: MeqatColors.primary,
      onPrimary: Colors.white,
      secondary: MeqatColors.accent,
      onSecondary: const Color(0xFF1A1405),
      error: MeqatColors.danger,
      onError: Colors.white,
      surface: MeqatColors.lightSurface,
      onSurface: MeqatColors.lightText,
      surfaceContainerHighest: MeqatColors.lightSurfaceAlt,
      outline: MeqatColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MeqatColors.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: MeqatColors.lightBg,
        foregroundColor: MeqatColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: MeqatColors.lightText,
        ),
      ),
      cardTheme: CardThemeData(
        color: MeqatColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: MeqatColors.lightBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MeqatColors.lightSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MeqatColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MeqatColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MeqatColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MeqatColors.danger),
        ),
        labelStyle: const TextStyle(color: MeqatColors.lightTextMuted),
        hintStyle: const TextStyle(color: MeqatColors.lightTextMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: MeqatColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MeqatColors.primary,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: MeqatColors.primary, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: MeqatColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: MeqatColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: MeqatColors.primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? MeqatColors.primary : MeqatColors.lightTextMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? MeqatColors.primary : MeqatColors.lightTextMuted,
            size: 24,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: MeqatColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MeqatColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: MeqatColors.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: MeqatColors.primaryLight,
      brightness: Brightness.dark,
      primary: MeqatColors.tealMint,
      onPrimary: const Color(0xFF041C1A),
      secondary: MeqatColors.accent,
      onSecondary: const Color(0xFF1A1405),
      error: const Color(0xFFFF6B6B),
      onError: const Color(0xFF280808),
      surface: MeqatColors.darkSurface,
      onSurface: MeqatColors.darkText,
      surfaceContainerHighest: MeqatColors.darkSurfaceAlt,
      outline: MeqatColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MeqatColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: MeqatColors.darkBg,
        foregroundColor: MeqatColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: MeqatColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: MeqatColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: MeqatColors.darkBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MeqatColors.darkSurfaceAlt,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MeqatColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MeqatColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MeqatColors.tealMint, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFF6B6B)),
        ),
        labelStyle: const TextStyle(color: MeqatColors.darkTextMuted),
        hintStyle: const TextStyle(color: MeqatColors.darkTextMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: MeqatColors.tealMint,
          foregroundColor: const Color(0xFF041C1A),
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MeqatColors.tealMint,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: MeqatColors.tealMint, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: MeqatColors.tealMint,
        foregroundColor: Color(0xFF041C1A),
        elevation: 4,
        shape: CircleBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: MeqatColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: MeqatColors.tealMint.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? MeqatColors.tealMint : MeqatColors.darkTextMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? MeqatColors.tealMint : MeqatColors.darkTextMuted,
            size: 24,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: MeqatColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MeqatColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: MeqatColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}

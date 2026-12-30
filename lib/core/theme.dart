import 'package:flutter/material.dart';

class MeqatColors {
  // Brand core
  static const Color primary = Color(0xFF0D6E6E);
  static const Color primaryDark = Color(0xFF084B4D);
  static const Color primaryLight = Color(0xFF14918B);
  static const Color accent = Color(0xFFE0A22E);
  static const Color accentSoft = Color(0xFFFFF4DC);
  static const Color tealMint = Color(0xFF2DD4BF);
  static const Color danger = Color(0xFFD94A4A);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color success = Color(0xFF1B8E5A);
  static const Color successSoft = Color(0xFFE8F7EF);
  static const Color info = Color(0xFF2B6CB0);
  static const Color infoSoft = Color(0xFFEBF4FC);

  // Light surfaces (frosted over aqua-mist backdrop)
  static const Color lightBg = Color(0xFFEAF4F5);
  static const Color lightSurface = Color(0xB8FFFFFF);
  static const Color lightSurfaceAlt = Color(0x88FFFFFF);
  static const Color lightBorder = Color(0xCCFFFFFF);
  static const Color lightText = Color(0xFF0C2126);
  static const Color lightTextMuted = Color(0xFF476068);

  // Dark surfaces (frosted over deep oceanic obsidian backdrop)
  static const Color darkBg = Color(0xFF07161B);
  static const Color darkSurface = Color(0x7A112A31);
  static const Color darkSurfaceAlt = Color(0x6616343B);
  static const Color darkBorder = Color(0x2EFFFFFF);
  static const Color darkText = Color(0xFFF0F7F8);
  static const Color darkTextMuted = Color(0xFF9EB5BC);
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
      surface: Colors.white,
      onSurface: MeqatColors.lightText,
      surfaceContainerHighest: Colors.white.withValues(alpha: 0.62),
      outline: Colors.white.withValues(alpha: 0.72),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MeqatColors.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: MeqatColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: MeqatColors.lightText,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.56),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.78), width: 1.1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.58),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.80)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.82), width: 1.1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MeqatColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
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
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MeqatColors.primaryDark,
          backgroundColor: Colors.white.withValues(alpha: 0.36),
          minimumSize: const Size(0, 50),
          side: BorderSide(color: MeqatColors.primary.withValues(alpha: 0.45), width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white.withValues(alpha: 0.50),
        selectedColor: MeqatColors.primary.withValues(alpha: 0.16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.72), width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        color: MeqatColors.primaryDark.withValues(alpha: 0.10),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xF0F4FAFA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.85)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: MeqatColors.primaryLight,
      brightness: Brightness.dark,
      primary: MeqatColors.tealMint,
      onPrimary: const Color(0xFF04201E),
      secondary: MeqatColors.accent,
      onSecondary: const Color(0xFF1A1405),
      error: const Color(0xFFFF7070),
      onError: const Color(0xFF280808),
      surface: const Color(0xFF0E252B),
      onSurface: MeqatColors.darkText,
      surfaceContainerHighest: Colors.white.withValues(alpha: 0.08),
      outline: Colors.white.withValues(alpha: 0.16),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MeqatColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: MeqatColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: MeqatColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.07),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15), width: 1.1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.07),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16), width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MeqatColors.tealMint, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFFF7070)),
        ),
        labelStyle: const TextStyle(color: MeqatColors.darkTextMuted),
        hintStyle: const TextStyle(color: MeqatColors.darkTextMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: MeqatColors.tealMint,
          foregroundColor: const Color(0xFF04201E),
          minimumSize: const Size(0, 50),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
          backgroundColor: Colors.white.withValues(alpha: 0.05),
          minimumSize: const Size(0, 50),
          side: BorderSide(color: MeqatColors.tealMint.withValues(alpha: 0.45), width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white.withValues(alpha: 0.07),
        selectedColor: MeqatColors.tealMint.withValues(alpha: 0.22),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.16), width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.white.withValues(alpha: 0.12),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xE810282E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}

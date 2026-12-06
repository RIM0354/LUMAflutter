import 'package:flutter/material.dart';

class AppTheme {
  static const appName = 'LUMA';

  static const background = Color(0xFFF6F3EE);
  static const surface = Colors.white;
  static const ink = Color(0xFF111111);
  static const muted = Color(0xFF8A8580);
  static const hairline = Color(0xFFE2DDD5);
  static const accent = Color(0xFFFF5A1F);
  static const navInactive = Color(0xFFA8A39C);
  static const danger = Color(0xFF8B1E1E);

  static const priceStyle = TextStyle(
    color: ink,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const labelStyle = TextStyle(
    color: muted,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.8,
  );

  static const titleStyle = TextStyle(
    color: ink,
    fontSize: 22,
    fontWeight: FontWeight.w300,
    letterSpacing: 2,
  );

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: ink,
      onPrimary: Colors.white,
      secondary: accent,
      onSecondary: Colors.white,
      surface: surface,
      onSurface: ink,
      error: danger,
    );
    const sharp = RoundedRectangleBorder(borderRadius: BorderRadius.zero);
    const buttonText = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: hairline)),
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 18,
          fontWeight: FontWeight.w400,
          letterSpacing: 6,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        labelStyle: TextStyle(color: muted, letterSpacing: 0.5),
        floatingLabelStyle: TextStyle(color: ink),
        prefixIconColor: muted,
        suffixIconColor: muted,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: hairline),
        ),
        disabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: ink, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: sharp,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: ink),
          shape: sharp,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: buttonText,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: navInactive,
        unselectedIconTheme: IconThemeData(size: 24),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedIconTheme: IconThemeData(size: 28),
        selectedLabelStyle: TextStyle(
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: TextStyle(letterSpacing: 1),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: ink),
      dividerTheme: const DividerThemeData(color: hairline, thickness: 1),
    );
  }
}

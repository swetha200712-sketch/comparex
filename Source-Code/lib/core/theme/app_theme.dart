import 'package:flutter/material.dart';

/// Simple, modern, citizen-friendly Material 3 theme for CompareX.
/// Palette: Dark Green primary, pure White cards, and soft Light background.
class AppTheme {
  AppTheme._();

  // Brand Palette (Light)
  static const Color darkGreen = Color(0xFF14532D);
  static const Color mediumGreen = Color(0xFF166534);
  static const Color lightGreenTint = Color(0xFFE1EFE6);
  static const Color lightBackground = Color(0xFFF3F8F5);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color softBorder = Color(0xFFD1E2D7);
  static const Color inkPrimary = Color(0xFF12261B);
  static const Color inkMuted = Color(0xFF476053);

  // Brand Palette (Dark Mode)
  static const Color darkBackground = Color(0xFF0C1811);
  static const Color darkSurface = Color(0xFF14261B);
  static const Color darkSurfaceAlt = Color(0xFF1C3325);
  static const Color darkPrimary = Color(0xFF4ADE80);
  static const Color darkBorder = Color(0xFF284735);

  static TextTheme _buildTextTheme(Color primaryColor, Color mutedColor) {
    return TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primaryColor,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: primaryColor,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        height: 1.35,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 15.5,
        color: primaryColor,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        color: primaryColor,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        color: mutedColor,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
    );
  }

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: darkGreen,
      brightness: Brightness.light,
      primary: darkGreen,
      onPrimary: Colors.white,
      secondary: mediumGreen,
      onSecondary: Colors.white,
      primaryContainer: lightGreenTint,
      onPrimaryContainer: darkGreen,
      surface: surfaceWhite,
      onSurface: inkPrimary,
      onSurfaceVariant: inkMuted,
      outlineVariant: softBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: lightBackground,
      textTheme: _buildTextTheme(inkPrimary, inkMuted),
      iconTheme: const IconThemeData(color: darkGreen, size: 22),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: surfaceWhite,
        foregroundColor: inkPrimary,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: darkGreen,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: softBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkGreen,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          side: const BorderSide(color: softBorder, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: softBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: softBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkGreen, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightGreenTint,
        selectedColor: darkGreen,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: darkGreen,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide.none,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceWhite,
        surfaceTintColor: Colors.transparent,
        indicatorColor: lightGreenTint,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? darkGreen : inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? darkGreen : inkMuted,
            size: 24,
          );
        }),
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: darkPrimary,
      brightness: Brightness.dark,
      primary: darkPrimary,
      onPrimary: darkBackground,
      primaryContainer: darkSurfaceAlt,
      onPrimaryContainer: const Color(0xFFD7F5E3),
      surface: darkSurface,
      onSurface: const Color(0xFFECF7F0),
      onSurfaceVariant: const Color(0xFFA0BBA9),
      outlineVariant: darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackground,
      textTheme: _buildTextTheme(const Color(0xFFECF7F0), const Color(0xFFA0BBA9)),
      iconTheme: const IconThemeData(color: darkPrimary, size: 22),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: darkSurface,
        foregroundColor: Color(0xFFECF7F0),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: darkSurfaceAlt,
        height: 68,
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// AksharaPlay Material 3 Palette:
/// Sky Blue, Lavender, Warm Cream, Light Green — calm, dyslexia-friendly contrast, rounded cards.
class AksharaPalette {
  static const skyBlue = Color(0xFF4BA3D9);
  static const skySoft = Color(0xFFE6F4FC);
  static const lavender = Color(0xFF8B7AD6);
  static const lavenderSoft = Color(0xFFF0ECFA);
  static const warmCream = Color(0xFFFFF8EC);
  static const creamCard = Color(0xFFFFFFFF);
  static const lightGreen = Color(0xFF5FB88B);
  static const greenSoft = Color(0xFFE8F7EF);
  static const amberSoft = Color(0xFFFFF1D6);
  static const amberAccent = Color(0xFFE39E25);
  static const ink = Color(0xFF1F2A37);
  static const inkMuted = Color(0xFF526173);
  static const gentleCoral = Color(0xFFE07A6B);
  static const coralSoft = Color(0xFFFCEEEB);
}

String fontFamilyForLanguage(String langCode) {
  switch (langCode) {
    case 'ta':
      return 'NotoSansTamil';
    case 'hi':
      return 'NotoSansDevanagari';
    default:
      return 'NotoSans';
  }
}

ThemeData buildAksharaTheme({String languageCode = 'en'}) {
  final font = fontFamilyForLanguage(languageCode);
  const scheme = ColorScheme.light(
    primary: AksharaPalette.skyBlue,
    onPrimary: Colors.white,
    primaryContainer: AksharaPalette.skySoft,
    onPrimaryContainer: AksharaPalette.ink,
    secondary: AksharaPalette.lavender,
    onSecondary: Colors.white,
    secondaryContainer: AksharaPalette.lavenderSoft,
    onSecondaryContainer: AksharaPalette.ink,
    tertiary: AksharaPalette.lightGreen,
    onTertiary: Colors.white,
    tertiaryContainer: AksharaPalette.greenSoft,
    onTertiaryContainer: AksharaPalette.ink,
    surface: AksharaPalette.warmCream,
    onSurface: AksharaPalette.ink,
    error: AksharaPalette.gentleCoral,
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AksharaPalette.warmCream,
    fontFamily: font,
    appBarTheme: AppBarTheme(
      backgroundColor: AksharaPalette.warmCream,
      foregroundColor: AksharaPalette.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: font,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AksharaPalette.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: AksharaPalette.creamCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFFE9E2D4), width: 1.2),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AksharaPalette.skyBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(120, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: TextStyle(fontFamily: font, fontSize: 17, fontWeight: FontWeight.w700),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AksharaPalette.ink,
        minimumSize: const Size(120, 54),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        side: const BorderSide(color: AksharaPalette.skyBlue, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: TextStyle(fontFamily: font, fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD9D2C5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD9D2C5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AksharaPalette.skyBlue, width: 2),
      ),
    ),
    textTheme: TextTheme(
      displaySmall: TextStyle(fontFamily: font, fontSize: 32, fontWeight: FontWeight.w700, height: 1.25, color: AksharaPalette.ink),
      headlineMedium: TextStyle(fontFamily: font, fontSize: 26, fontWeight: FontWeight.w700, height: 1.3, color: AksharaPalette.ink),
      titleLarge: TextStyle(fontFamily: font, fontSize: 21, fontWeight: FontWeight.w700, height: 1.35, color: AksharaPalette.ink),
      titleMedium: TextStyle(fontFamily: font, fontSize: 17, fontWeight: FontWeight.w600, height: 1.4, color: AksharaPalette.ink),
      bodyLarge: TextStyle(fontFamily: font, fontSize: 16, height: 1.5, color: AksharaPalette.ink),
      bodyMedium: TextStyle(fontFamily: font, fontSize: 14, height: 1.45, color: AksharaPalette.inkMuted),
    ),
  );
}

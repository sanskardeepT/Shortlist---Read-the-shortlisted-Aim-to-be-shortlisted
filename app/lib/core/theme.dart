import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ShortlistTheme {
  static const Color lightBg = Color(0xFFFAF8F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE4E1DA);
  static const Color lightInk = Color(0xFF18181B);
  static const Color lightMuted = Color(0xFF52525B);
  static const Color lightAccent = Color(0xFFB83A24);

  static const Color darkBg = Color(0xFF141413);
  static const Color darkSurface = Color(0xFF1E1E1C);
  static const Color darkBorder = Color(0xFF2E2E2A);
  static const Color darkInk = Color(0xFFECEAE4);
  static const Color darkMuted = Color(0xFFA1A1AA);
  static const Color darkAccent = Color(0xFFE06D53);

  static TextTheme _buildTextTheme(Brightness brightness, String langCode) {
    final isDark = brightness == Brightness.dark;
    final ink = isDark ? darkInk : lightInk;
    final muted = isDark ? darkMuted : lightMuted;

    TextStyle headlineStyle(double size, FontWeight weight) {
      if (langCode == 'mr') {
        return GoogleFonts.tiroDevanagariMarathi(
          fontSize: size,
          fontWeight: weight,
          color: ink,
          height: 1.45,
        );
      }
      if (langCode == 'hi') {
        return GoogleFonts.tiroDevanagariHindi(
          fontSize: size,
          fontWeight: weight,
          color: ink,
          height: 1.45,
        );
      }
      return GoogleFonts.lora(
        fontSize: size,
        fontWeight: weight,
        color: ink,
        height: 1.35,
      );
    }

    TextStyle bodyStyle(double size, {Color? color}) {
      if (langCode == 'hi' || langCode == 'mr') {
        return GoogleFonts.notoSansDevanagari(
          fontSize: size,
          color: color ?? ink,
          height: 1.55,
        );
      }
      return GoogleFonts.inter(
        fontSize: size,
        color: color ?? ink,
        height: 1.5,
      );
    }

    return TextTheme(
      headlineSmall: headlineStyle(20, FontWeight.w700),
      titleLarge: headlineStyle(18, FontWeight.w600),
      titleMedium: bodyStyle(16).copyWith(fontWeight: FontWeight.w600),
      bodyLarge: bodyStyle(16),
      bodyMedium: bodyStyle(15),
      bodySmall: bodyStyle(13, color: muted),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: muted,
      ),
    );
  }

  static ThemeData light(String langCode) => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBg,
        colorScheme: const ColorScheme.light(
          primary: lightAccent,
          onPrimary: Colors.white,
          surface: lightSurface,
          onSurface: lightInk,
          outline: lightBorder,
        ),
        textTheme: _buildTextTheme(Brightness.light, langCode),
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBg,
          foregroundColor: lightInk,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        dividerTheme: const DividerThemeData(color: lightBorder, thickness: 1),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );

  static ThemeData dark(String langCode) => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        colorScheme: const ColorScheme.dark(
          primary: darkAccent,
          onPrimary: Color(0xFF141413),
          surface: darkSurface,
          onSurface: darkInk,
          outline: darkBorder,
        ),
        textTheme: _buildTextTheme(Brightness.dark, langCode),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBg,
          foregroundColor: darkInk,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        dividerTheme: const DividerThemeData(color: darkBorder, thickness: 1),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );
}

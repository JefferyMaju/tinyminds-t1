import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// TinyMinds Design System
/// Ported from the React CSS custom-property design tokens.
/// Palette: blueberry ink on soft lilac paper, with mint/sun/coral/sky/pink accents.
class AppColors {
  static const paper    = Color(0xFFF6F3FF);
  static const card     = Color(0xFFFFFFFF);
  static const ink      = Color(0xFF2A2350);
  static const inkSoft  = Color(0xFF655E92);
  static const line     = Color(0xFFE7E1FB);
  static const grape     = Color(0xFF6E5BF0);
  static const grapeDark = Color(0xFF5343CC);
  static const mint  = Color(0xFF1FBF8F);
  static const sun   = Color(0xFFFFC542);
  static const coral = Color(0xFFFF7B6B);
  static const sky   = Color(0xFF37B4F0);
  static const pink  = Color(0xFFFF8FC0);
  static const leaf  = Color(0xFF7DCB4B);

  static Color bandTone(int score) {
    if (score >= 82) return mint;
    if (score >= 72) return sky;
    if (score >= 55) return sun;
    return coral;
  }

  static String bandLabel(int score) {
    if (score >= 82) return 'Strong area';
    if (score >= 72) return 'Doing well';
    if (score >= 55) return 'Developing';
    return 'Needs more practice';
  }
}

class AppRadius {
  static const lg   = 28.0;
  static const md   = 20.0;
  static const sm   = 14.0;
  static const pill = 999.0;
}


class AppShadow {
  static final card = [
    BoxShadow(
      color: Color(0x1A2A2350),
      offset: Offset(0, 6),
      blurRadius: 0,
    ),
  ];
}
class AppTheme {
  static ThemeData build({bool highContrast = false, bool easyFont = false, bool bigText = false}) {
    final base = bigText ? 16.0 : 14.0;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.grape,
        primary: AppColors.grape,
        secondary: AppColors.mint,
        tertiary: AppColors.sun,
        surface: highContrast ? Colors.white : AppColors.paper,
        onSurface: highContrast ? const Color(0xFF101020) : AppColors.ink,
      ),
      scaffoldBackgroundColor: highContrast ? Colors.white : AppColors.paper,
      textTheme: _buildTextTheme(easyFont, base),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: highContrast ? const Color(0xFF101020) : AppColors.line, width: highContrast ? 3.5 : 3),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.grape,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 60),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.baloo2(fontSize: base + 3, fontWeight: FontWeight.w700),
          elevation: 0,
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(bool easy, double base) {
    TextStyle d(double s) => (easy ? GoogleFonts.lexend : GoogleFonts.baloo2)(
      fontSize: s, fontWeight: FontWeight.w800, height: 1.12, color: AppColors.ink);
    TextStyle b(double s, FontWeight w) => (easy ? GoogleFonts.lexend : GoogleFonts.nunito)(
      fontSize: s, fontWeight: w, color: AppColors.ink);
    return TextTheme(
      displayLarge:  d(base + 22), displayMedium: d(base + 14), displaySmall: d(base + 8),
      headlineLarge: d(base + 6),  headlineMedium: d(base + 4), headlineSmall: d(base + 2),
      titleLarge:    b(base + 4, FontWeight.w800), titleMedium: b(base + 2, FontWeight.w800),
      bodyLarge:     b(base + 2, FontWeight.w400), bodyMedium: b(base, FontWeight.w400),
      bodySmall:     b(base - 2, FontWeight.w400), labelSmall: b(base - 3, FontWeight.w800),
    ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
  }
}


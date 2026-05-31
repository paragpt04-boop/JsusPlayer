import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppColors {
  // Gradiente morado/azul estilo IPTV
  static const bg1 = Color(0xFF0D0620);
  static const bg2 = Color(0xFF1A0D35);
  static const bg3 = Color(0xFF2D1B55);
  static const bg4 = Color(0xFF3D2570);

  static const gradStart = Color(0xFF1A0D35);
  static const gradMid = Color(0xFF2D1B55);
  static const gradEnd = Color(0xFF0D0620);

  static const accent = Color(0xFFE040FB);
  static const accentBlue = Color(0xFF7C4DFF);
  static const accentPink = Color(0xFFFF4081);
  static const gold = Color(0xFFFFD700);
  static const green = Color(0xFF00E676);
  static const red = Color(0xFFFF1744);

  static const navBg = Color(0xFF1E0D3E);
  static const navSelected = Color(0xFFE040FB);

  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB39DDB);
  static const textMuted = Color(0xFF7E57C2);

  static const cardBg = Color(0xFF1E0D3E);
  static const cardBorder = Color(0xFF3D2570);

  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A0D35), Color(0xFF0D0620), Color(0xFF1A1050)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFE040FB), Color(0xFF7C4DFF)],
  );

  static const LinearGradient navGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1E0D3E), Color(0xFF0D0620)],
  );
}

class AppTheme {
  static ThemeData dark() {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: AppColors.bg1,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accentBlue,
        surface: AppColors.bg2,
        background: AppColors.bg1,
        error: AppColors.red,
        onPrimary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: _textTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.nunito(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder, width: 0.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bg3,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  static ThemeData light() => dark();

  static TextTheme _textTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.nunito(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
      headlineLarge: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      headlineMedium: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      bodyLarge: GoogleFonts.nunito(fontSize: 15, color: AppColors.textPrimary),
      bodyMedium: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
      bodySmall: GoogleFonts.nunito(fontSize: 11, color: AppColors.textMuted),
      labelLarge: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    );
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark);
  void toggle() => state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
}

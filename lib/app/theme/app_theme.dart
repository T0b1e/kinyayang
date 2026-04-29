import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const primaryGreen = Color(0xFF2E7D32);
  static const lightGreen = Color(0xFF4CAF50);
  static const greenSurface = Color(0xFFE8F5E9);
  static const teal = Color(0xFF00897B);
  static const amber = Color(0xFFFF9800);
  static const amberSurface = Color(0xFFFFF3E0);
  static const red = Color(0xFFEF5350);
  static const redSurface = Color(0xFFFFEBEE);
  static const background = Color(0xFFF5F7F5);
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF6B7280);
  static const divider = Color(0xFFE5E7EB);
}

/// Kanit  — display, headlines, titles, labels, buttons (UI chrome)
/// Sarabun — body, captions, descriptions, long-form Thai text
class AppTheme {
  AppTheme._();

  static TextTheme _buildTextTheme(TextTheme base) {
    // Sarabun as the body-text foundation; Kanit replaces heading/label slots.
    final s = GoogleFonts.sarabunTextTheme(base);
    return s.copyWith(
      displayLarge:  GoogleFonts.kanit(textStyle: s.displayLarge),
      displayMedium: GoogleFonts.kanit(textStyle: s.displayMedium),
      displaySmall:  GoogleFonts.kanit(textStyle: s.displaySmall),
      headlineLarge:  GoogleFonts.kanit(textStyle: s.headlineLarge,  fontWeight: FontWeight.w600),
      headlineMedium: GoogleFonts.kanit(textStyle: s.headlineMedium, fontWeight: FontWeight.w600),
      headlineSmall:  GoogleFonts.kanit(textStyle: s.headlineSmall,  fontWeight: FontWeight.w600),
      titleLarge:  GoogleFonts.kanit(textStyle: s.titleLarge,  fontWeight: FontWeight.w700),
      titleMedium: GoogleFonts.kanit(textStyle: s.titleMedium, fontWeight: FontWeight.w600),
      titleSmall:  GoogleFonts.kanit(textStyle: s.titleSmall,  fontWeight: FontWeight.w500),
      labelLarge:  GoogleFonts.kanit(textStyle: s.labelLarge,  fontWeight: FontWeight.w600),
      labelMedium: GoogleFonts.kanit(textStyle: s.labelMedium, fontWeight: FontWeight.w500),
      labelSmall:  GoogleFonts.kanit(textStyle: s.labelSmall),
      // bodyLarge / bodyMedium / bodySmall stay Sarabun (Thai body text)
    );
  }

  static ThemeData get light {
    final textTheme = _buildTextTheme(ThemeData.light().textTheme);
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        brightness: Brightness.light,
      ).copyWith(surface: AppColors.background),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.kanit(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.greenSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.kanit(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.primaryGreen : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primaryGreen, size: 22);
          }
          return const IconThemeData(color: AppColors.textSecondary, size: 22);
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 2,
        extendedTextStyle: GoogleFonts.kanit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData get dark {
    final textTheme = _buildTextTheme(ThemeData.dark().textTheme);
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        brightness: Brightness.dark,
      ),
      textTheme: textTheme,
    );
  }
}

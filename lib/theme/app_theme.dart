import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.moss,
      primary: AppColors.deepLeaf,
      secondary: AppColors.petalPink,
      surface: AppColors.paper,
      brightness: Brightness.light,
    );

    final textTheme = TextTheme(
      displayLarge: GoogleFonts.dmSerifDisplay(
        fontSize: 48,
        color: AppColors.ink,
        height: 1.05,
      ),
      displayMedium: GoogleFonts.dmSerifDisplay(
        fontSize: 34,
        color: AppColors.ink,
        height: 1.05,
      ),
      headlineMedium: GoogleFonts.dmSerifDisplay(
        fontSize: 28,
        color: AppColors.ink,
      ),
      headlineSmall: GoogleFonts.dmSerifDisplay(
        fontSize: 24,
        color: AppColors.ink,
        height: 1.08,
      ),
      titleLarge: GoogleFonts.nunito(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      titleMedium: GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        letterSpacing: 0.1,
      ),
      bodyLarge: GoogleFonts.nunito(
        fontSize: 16,
        height: 1.45,
        color: AppColors.ink,
      ),
      bodyMedium: GoogleFonts.nunito(
        fontSize: 14,
        height: 1.45,
        color: AppColors.ink.withValues(alpha: 0.82),
      ),
      labelLarge: GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
      labelMedium: GoogleFonts.nunito(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        color: AppColors.ink.withValues(alpha: 0.58),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: textTheme,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      cardTheme: const CardThemeData(
        color: AppColors.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(AppRadii.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.76),
        hintStyle: textTheme.bodyMedium,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(24),
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.md),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: AppColors.moss.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (Set<WidgetState> states) {
            final selected = states.contains(WidgetState.selected);
            return GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
              color: selected
                  ? AppColors.ink
                  : AppColors.ink.withValues(alpha: 0.64),
            );
          },
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (Set<WidgetState> states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected
                  ? AppColors.deepLeaf
                  : AppColors.ink.withValues(alpha: 0.62),
            );
          },
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) {
            return states.contains(WidgetState.selected)
                ? AppColors.deepLeaf
                : AppColors.moss.withValues(alpha: 0.2);
          },
        ),
        thumbColor: WidgetStateProperty.all<Color>(Colors.white),
      ),
    );
  }
}

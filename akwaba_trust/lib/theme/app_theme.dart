import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary
  static const Color primary = Color(0xFFCC3300);        // Deep orange-red
  static const Color primaryLight = Color(0xFFFF5722);
  static const Color accent = Color(0xFFD4A017);         // Gold/amber
  static const Color accentLight = Color(0xFFF5C842);

  // Background
  static const Color background = Color(0xFFF5F0E8);     // Warm cream
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFFAF7F2);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textMuted = Color(0xFF999999);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // Status
  static const Color online = Color(0xFFD4A017);
  static const Color loved = Color(0xFFD4A017);
  static const Color star = Color(0xFFD4A017);

  // Navigation
  static const Color navActive = Color(0xFFCC3300);
  static const Color navInactive = Color(0xFF888888);

  // Category tags
  static const Color historicalGem = Color(0xFF8B6914);
  static const Color naturalWonder = Color(0xFF2E7D32);
  static const Color culturalHeritage = Color(0xFFCC3300);
  static const Color artisanExperience = Color(0xFF7B4F00);
}

class AppTextStyles {
  static TextStyle get appBarTitle => GoogleFonts.montserrat(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  static TextStyle get appBarSubtitle => GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
        letterSpacing: 1.5,
      );

  static TextStyle get sectionTitle => GoogleFonts.montserrat(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  static TextStyle get cardTitle => GoogleFonts.montserrat(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textOnDark,
      );

  static TextStyle get cardSubtitle => GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textOnDark,
        letterSpacing: 1.2,
      );

  static TextStyle get cardMeta => GoogleFonts.montserrat(
        fontSize: 11,
        color: AppColors.textOnDark.withValues(alpha: 0.85),
      );

  static TextStyle get listTileTitle => GoogleFonts.montserrat(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  static TextStyle get listTileCategory => GoogleFonts.montserrat(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      );

  static TextStyle get listTileDescription => GoogleFonts.montserrat(
        fontSize: 12,
        color: AppColors.textMuted,
      );

  static TextStyle get ratingText => GoogleFonts.montserrat(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  static TextStyle get pulseTitle => GoogleFonts.montserrat(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  static TextStyle get pulseLabel => GoogleFonts.montserrat(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
        letterSpacing: 1.5,
      );

  static TextStyle get seeAll => GoogleFonts.montserrat(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      );

  static TextStyle get lovedBadge => GoogleFonts.montserrat(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.textOnDark,
        letterSpacing: 0.5,
      );

  static TextStyle get navLabel => GoogleFonts.montserrat(
        fontSize: 10,
        fontWeight: FontWeight.w500,
      );
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      useMaterial3: true,
      fontFamily: 'Montserrat',
      textTheme: GoogleFonts.montserratTextTheme(),
    );
  }
}

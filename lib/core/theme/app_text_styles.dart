import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// ─────────────────────────────────────────────
/// KATALOG APP — Typography System
/// Font: Outfit via google_fonts package
/// ─────────────────────────────────────────────
abstract class AppTextStyles {
  // ── Display / Hero Text ───────────────────────
  static TextStyle get displayLarge => GoogleFonts.outfit(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.grey900,
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle get displayMedium => GoogleFonts.outfit(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.grey900,
        letterSpacing: -0.3,
        height: 1.25,
      );

  // ── Headlines ─────────────────────────────────
  static TextStyle get headlineLarge => GoogleFonts.outfit(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.grey900,
        letterSpacing: -0.2,
        height: 1.3,
      );

  static TextStyle get headlineMedium => GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.grey900,
        height: 1.35,
      );

  static TextStyle get headlineSmall => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.grey900,
        height: 1.4,
      );

  // ── Body ──────────────────────────────────────
  static TextStyle get bodyLarge => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.grey700,
        height: 1.6,
      );

  static TextStyle get bodyMedium => GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.grey700,
        height: 1.55,
      );

  static TextStyle get bodySmall => GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.grey500,
        height: 1.5,
      );

  // ── Labels ────────────────────────────────────
  static TextStyle get labelLarge => GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.grey700,
        letterSpacing: 0.1,
      );

  static TextStyle get labelMedium => GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.grey500,
        letterSpacing: 0.2,
      );

  static TextStyle get labelSmall => GoogleFonts.outfit(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.grey500,
        letterSpacing: 0.3,
      );

  // ── Price / Currency ──────────────────────────
  static TextStyle get priceHero => GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.navyDeep,
        letterSpacing: -0.3,
      );

  static TextStyle get priceRegular => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.navyDeep,
      );

  static TextStyle get priceStrikethrough => GoogleFonts.outfit(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.grey500,
        decoration: TextDecoration.lineThrough,
      );

  // ── Buttons ───────────────────────────────────
  static TextStyle get buttonLarge => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
        letterSpacing: 0.2,
      );

  static TextStyle get buttonMedium => GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
        letterSpacing: 0.1,
      );

  // ── Special / Accent ──────────────────────────
  static TextStyle get caption => GoogleFonts.outfit(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: AppColors.grey500,
        height: 1.4,
      );

  static TextStyle get badge => GoogleFonts.outfit(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.white,
        letterSpacing: 0.5,
      );

  static TextStyle get splashTitle => GoogleFonts.outfit(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: AppColors.white,
        letterSpacing: -1.0,
        height: 1.1,
      );

  static TextStyle get splashSubtitle => GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: const Color(0xBBFFFFFF),
        letterSpacing: 2.0,
      );
}
import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────
/// KATALOG APP — Color System
/// Brand palette: Deep Navy + Steel Blue + White
/// ─────────────────────────────────────────────
abstract class AppColors {
  // ── Primary Brand Colors ──────────────────────
  static const Color navyDeep = Color(0xFF1A3263);      // Primary brand — deep navy
  static const Color steelBlue = Color(0xFF547792);     // Secondary — muted steel blue
  static const Color white = Color(0xFFFFFFFF);         // Pure white

  // ── Navy Shades (from deep → light) ──────────
  static const Color navyDark = Color(0xFF0F1F3D);      // Darker navy for text/borders
  static const Color navyMid = Color(0xFF1A3263);       // Same as navyDeep (alias)
  static const Color navyLight = Color(0xFF2B4A82);     // Lighter navy for hover states
  static const Color navyGhost = Color(0xFFE8EDF6);     // Very light navy tint for backgrounds

  // ── Steel Blue Shades ─────────────────────────
  static const Color steelDark = Color(0xFF3D5A70);     // Darker steel for depth
  static const Color steelMid = Color(0xFF547792);      // Same as steelBlue (alias)
  static const Color steelLight = Color(0xFF7A9BB5);    // Lighter steel for icons
  static const Color steelGhost = Color(0xFFEDF2F6);    // Ghost steel for cards/surfaces

  // ── Neutral Grays ─────────────────────────────
  static const Color grey100 = Color(0xFFF5F7FA);       // Page background
  static const Color grey200 = Color(0xFFEAEDF2);       // Dividers, card borders
  static const Color grey300 = Color(0xFFD1D9E0);       // Disabled states
  static const Color grey500 = Color(0xFF8A97A8);       // Placeholder text
  static const Color grey700 = Color(0xFF4A5568);       // Body text
  static const Color grey900 = Color(0xFF1A202C);       // Headings / primary text

  // ── Semantic Colors ───────────────────────────
  static const Color success = Color(0xFF2ECC71);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color info = Color(0xFF3498DB);

  // ── Gradients ─────────────────────────────────
  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyDeep, steelBlue],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [navyDark, navyDeep, steelBlue],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient cardOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC1A3263)],
  );
}
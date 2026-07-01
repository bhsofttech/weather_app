import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color primaryBackground = Color(0xFF0F172A);
  static const Color secondaryBackground = Color(0xFF172033);
  static const Color surfaceCards = Color(0xFF1E293B);
  static const Color elevatedCards = Color(0xFF263447);

  // Accents
  static const Color primaryAccent = Color(0xFF5AA9FF);
  static const Color secondaryAccent = Color(0xFF7CC8FF);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFEF4444);
  static const Color divider = Color(0xFF334155);
  static const Color border = Color(0xFF3A4B63);

  // Text Colors
  static const Color primaryText = Color(0xFFF8FAFC);
  static const Color secondaryText = Color(0xFFCBD5E1);
  static const Color hintText = Color(0xFF94A3B8);
  static const Color disabledText = Color(0xFF64748B);

  // Icons and Navigation
  static const Color iconDefault = Color(0xFFDCE7F5);
  static const Color selectedIcon = Color(0xFF5AA9FF);
  static const Color navigationSelected = Color(0xFF5AA9FF);
  static const Color navigationUnselected = Color(0xFF94A3B8);

  // Weather Condition Colors
  static const Color sunny = Color(0xFFFDB813);
  static const Color cloudy = Color(0xFFB8C4D9);
  static const Color rain = Color(0xFF60A5FA);
  static const Color storm = Color(0xFF6366F1);
  static const Color snow = Color(0xFFE2F3FF);
  static const Color wind = Color(0xFF7DD3FC);
  static const Color humidity = Color(0xFF38BDF8);
  static const Color uv = Color(0xFFF59E0B);
  static const Color moon = Color(0xFFD6D3FF);

  // Keep old names mapped to new ones for compatibility (temporary/fallback)
  static const Color scaffoldBackground = primaryBackground;
  static const Color appBarBackground = primaryBackground;
  static const Color containerBackground = secondaryBackground;
  static const Color cardBackground = surfaceCards;
  static const Color textPrimary = primaryText;
  static const Color textSecondary = secondaryText;
  static const Color primaryBlue = primaryAccent;
}

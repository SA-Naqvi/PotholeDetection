import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color bgPrimary = Color(0xFFF8FAFC);
  static const Color bgSecondary = Color(0xFFFFFFFF);
  static const Color bgTertiary = Color(0xFFF1F5F9);
  static const Color bgInput = Color(0xFFF8FAFC);
  static const Color bgOverlay = Color(0xE6FFFFFF);

  static const Color accentPrimary = Color(0xFF4F46E5); // Royal Indigo
  static const Color accentHover = Color(0xFF4338CA);
  static const Color accentSubtle = Color(0xFFEEF2FF);
  static const Color accentGlow = Color(0x1F4F46E5);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textInverse = Color(0xFFFFFFFF);

  static const Color severityLow = Color(0xFF059669);
  static const Color severityMedium = Color(0xFFD97706);
  static const Color severityHigh = Color(0xFFDC2626);

  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF4F46E5);

  static const Color borderSubtle = Color(0x0E0F172A);
  static const Color borderDefault = Color(0x1A0F172A);
  static const Color borderFocus = Color(0xFF4F46E5);

  static final List<BoxShadow> shadowCard = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.03),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static final List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static final List<BoxShadow> shadowDropdown = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];
}


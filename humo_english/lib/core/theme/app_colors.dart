import 'package:flutter/material.dart';

/// Color tokens for Humo English (WCAG AA compliant).
class AppColors {
  const AppColors._();

  // Brand & Core
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryBluePressed = Color(0xFF1D4ED8);
  static const Color lightBlue = Color(0xFF60A5FA);
  static const Color successGreen = Color(0xFF10B981);
  static const Color softMint = Color(0xFFD1FAE5);
  static const Color warmStreak = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);

  // Light Theme
  static const Color lightBackground = Color(0xFFF6F9FF);
  static const Color lightGlassSurface = Color(0x99FFFFFF); // rgba(255,255,255,0.60)
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightSecondaryText = Color(0xFF64748B);
  static const Color lightGlassBorder = Color(0x66FFFFFF);

  // Dark Theme
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkGlassSurface = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkSecondaryText = Color(0xFF94A3B8);
  static const Color darkGlassBorder = Color(0x40FFFFFF);

  // Skill Accents
  static const Color skillReading = Color(0xFF2563EB);
  static const Color skillListening = Color(0xFF14B8A6);
  static const Color skillWriting = Color(0xFF6366F1);
  static const Color skillSpeaking = Color(0xFF10B981);
  static const Color skillTranslation = Color(0xFF0EA5E9);
  static const Color skillVocabulary = Color(0xFF059669);
}

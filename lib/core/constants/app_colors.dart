import 'package:flutter/material.dart';

/// Design tokens and color constants for BANKAI BASKETBALL.
///
/// Follows PRD section 12.2 and AGENTS.md section 1.
abstract final class AppColors {
  // Brand Triad
  static const Color iceSilver = Color(0xFFDDE3E8);
  static const Color deepAubergine = Color(0xFF3A0F34);
  static const Color marigold = Color(0xFFEAAA00);

  // Dark Theme Tokens (Hero Theme)
  static const Color darkBackground = Color(0xFF1A0618);
  static const Color darkSurface = Color(0xFF2A0B26);
  static const Color darkSurfaceElevated = Color(0xFF3A0F34);
  static const Color darkOutline = Color(0xFF5A2B52);
  static const Color darkPrimary = marigold;
  static const Color darkOnPrimary = Color(0xFF2A0B26);
  static const Color darkSecondary = iceSilver;
  static const Color darkTextPrimary = Color(0xFFF4F6F8);
  static const Color darkTextSecondary = Color(0xB3DDE3E8); // 70% opacity

  // Light Theme Tokens
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFDDE3E8);
  static const Color lightOutline = Color(0xFFC3CBD2);
  static const Color lightPrimary = deepAubergine;
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightAccent = marigold;
  static const Color lightTextPrimary = Color(0xFF1F0A1C);
  static const Color lightTextSecondary = Color(0xB31F0A1C); // 70% opacity

  // Semantic Status Colors
  static const Color success = Color(0xFF2E9E6B);
  static const Color warning = marigold;
  static const Color error = Color(0xFFD64545);
  static const Color info = Color(0xFF4F8FD6);
}

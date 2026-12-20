import 'package:material_ui/material_ui.dart';

/// Design tokens and color constants for BANKAI BASKETBALL.
///
/// Follows PRD section 12.2 and AGENTS.md section 1. The palette is built
/// around a court at night: deep aubergine ink, ice silver markings and a
/// single marigold light source.
abstract final class AppColors {
  // Brand Triad
  static const Color iceSilver = Color(0xFFDDE3E8);
  static const Color deepAubergine = Color(0xFF3A0F34);
  static const Color marigold = Color(0xFFEAAA00);

  // Dark Theme Tokens (Hero Theme)
  static const Color darkBackground = Color(0xFF140613);
  static const Color darkSurface = Color(0xFF200A1D);
  static const Color darkSurfaceElevated = Color(0xFF2F0D29);
  static const Color darkOutline = Color(0xFF4A1F42);
  static const Color darkPrimary = marigold;
  static const Color darkOnPrimary = Color(0xFF200A1D);
  static const Color darkSecondary = iceSilver;
  static const Color darkTextPrimary = Color(0xFFF4F6F8);
  static const Color darkTextSecondary = Color(0xB3DDE3E8); // 70% opacity

  // Light Theme Tokens (Ice Silver Base + Deep Aubergine Structure)
  static const Color lightBackground = Color(0xFFF4F6F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFE5EAEE);
  static const Color lightOutline = Color(0xFFC3CBD2);
  static const Color lightPrimary = deepAubergine;
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightAccent = marigold;
  static const Color lightTextPrimary = Color(0xFF1F0A1C);
  static const Color lightTextSecondary = Color(0xFF5A3A55);

  // Court markings
  //
  // These tokens carry the "painted floor" language of the design system:
  // hairline baselines, faded chalk and the marigold wash used behind keys.
  static const Color courtLineDark = Color(0x33DDE3E8); // 20% chalk
  static const Color courtLineLight = Color(0x333A0F34); // 20% aubergine
  static const Color paintWashDark = Color(0x1FEAAA00); // 12% marigold
  static const Color paintWashLight = Color(0x24EAAA00); // 14% marigold
  static const Color scoreboard = Color(0xFF0C030A);
  static const Color marigoldDeep = Color(0xFFB57F00);

  // Semantic Status Colors
  static const Color success = Color(0xFF2E9E6B);
  static const Color successBright = Color(0xFF66E2A3);
  static const Color successDeep = Color(0xFF135A37);
  static const Color warning = marigold;
  static const Color error = Color(0xFFD64545);
  static const Color info = Color(0xFF4F8FD6);
}

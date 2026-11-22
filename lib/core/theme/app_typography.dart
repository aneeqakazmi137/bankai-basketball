import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';

/// Typography styles for BANKAI BASKETBALL.
///
/// Follows PRD section 12.3:
/// Display 40/44, Headline 28/32, Title 20/24, Body 16/24, BodySmall 14/20, Label 12/16.
abstract final class AppTypography {
  // Display & Large Numbers
  static const TextStyle display = TextStyle(
    fontSize: 40,
    height: 44 / 40,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static const TextStyle statNumber = TextStyle(
    fontSize: 32,
    height: 36 / 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );

  // Headlines
  static const TextStyle headline = TextStyle(
    fontSize: 28,
    height: 32 / 28,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
  );

  // Titles
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.15,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    height: 22 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
  );

  // Body
  static const TextStyle body = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.25,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.25,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.4,
  );

  // Labels & Chips (Uppercase with letter spacing)
  static const TextStyle label = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );

  static const TextStyle chipLabel = TextStyle(
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
  );

  // Theme TextTheme builders
  static TextTheme darkTextTheme() {
    return const TextTheme(
      displayLarge: display,
      headlineMedium: headline,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      bodyLarge: body,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: label,
      labelSmall: chipLabel,
    ).apply(
      bodyColor: AppColors.darkTextPrimary,
      displayColor: AppColors.darkTextPrimary,
    );
  }

  static TextTheme lightTextTheme() {
    return const TextTheme(
      displayLarge: display,
      headlineMedium: headline,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      bodyLarge: body,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: label,
      labelSmall: chipLabel,
    ).apply(
      bodyColor: AppColors.lightTextPrimary,
      displayColor: AppColors.lightTextPrimary,
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';

/// Typography for BANKAI BASKETBALL.
///
/// Two bundled, offline families carry the identity:
/// - Barlow Condensed (scoreboard): display, headlines, numbers and titles.
/// - Inter (chalk): body copy, labels, inputs and long text.
///
/// Follows PRD section 12.3. Scale: Display 40/44, Headline 30/32,
/// Title 20/24, Body 16/24, BodySmall 13/18, Label 12/16.
abstract final class AppTypography {
  static const String scoreboardFamily = 'Barlow Condensed';
  static const String chalkFamily = 'Inter';

  static const List<FontFeature> _tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  // Display & Large Numbers
  static const TextStyle display = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 44,
    height: 44 / 44,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
  );

  /// The oversized numeral used on the home court header and summary.
  static const TextStyle scoreboardNumber = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 64,
    height: 60 / 64,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle statNumber = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 34,
    height: 34 / 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    fontFeatures: _tabularFigures,
  );

  // Headlines
  static const TextStyle headline = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 30,
    height: 32 / 30,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  // Titles
  static const TextStyle titleLarge = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 22,
    height: 26 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 19,
    height: 23 / 19,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  // Body
  static const TextStyle body = TextStyle(
    fontFamily: chalkFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: chalkFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: chalkFamily,
    fontSize: 13,
    height: 19 / 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  // Labels & Chips
  static const TextStyle label = TextStyle(
    fontFamily: chalkFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static const TextStyle chipLabel = TextStyle(
    fontFamily: chalkFamily,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  /// Section marker in the scoreboard face: used for section titles.
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  /// Button face used by the theme and the shared button widgets.
  static const TextStyle button = TextStyle(
    fontFamily: scoreboardFamily,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
  );

  // Theme TextTheme builders
  static TextTheme darkTextTheme() {
    return const TextTheme(
      displayLarge: display,
      displayMedium: scoreboardNumber,
      displaySmall: statNumber,
      headlineLarge: headline,
      headlineMedium: headline,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      titleSmall: titleSmall,
      bodyLarge: body,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: button,
      labelMedium: label,
      labelSmall: chipLabel,
    ).apply(
      bodyColor: AppColors.darkTextPrimary,
      displayColor: AppColors.darkTextPrimary,
    );
  }

  static TextTheme lightTextTheme() {
    return const TextTheme(
      displayLarge: display,
      displayMedium: scoreboardNumber,
      displaySmall: statNumber,
      headlineLarge: headline,
      headlineMedium: headline,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      titleSmall: titleSmall,
      bodyLarge: body,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: button,
      labelMedium: label,
      labelSmall: chipLabel,
    ).apply(
      bodyColor: AppColors.lightTextPrimary,
      displayColor: AppColors.lightTextPrimary,
    );
  }
}

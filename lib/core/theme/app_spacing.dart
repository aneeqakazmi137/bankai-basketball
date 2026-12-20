import 'package:material_ui/material_ui.dart';

/// Spacing and sizing tokens on a 4 dp grid for BANKAI BASKETBALL.
///
/// Follows PRD section 12.4: 4, 8, 12, 16, 24, 32, 48.
abstract final class AppSpacing {
  // Grid units
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;

  // Standard Screen Layout
  static const double screenMarginHorizontal = 16.0;
  static const double sectionGapVertical = 20.0;
  static const double maxContentWidth = 680.0;

  // Corner Radii
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusHero = 20.0;
  static const double radiusPill = 999.0;

  // Edge Insets Helpers
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenMarginHorizontal,
    vertical: lg,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets heroPadding = EdgeInsets.all(xl);

  // Border Radius Objects
  static const BorderRadius roundedSm = BorderRadius.all(
    Radius.circular(radiusSm),
  );
  static const BorderRadius roundedMd = BorderRadius.all(
    Radius.circular(radiusMd),
  );
  static const BorderRadius roundedHero = BorderRadius.all(
    Radius.circular(radiusHero),
  );
  static const BorderRadius roundedPill = BorderRadius.all(
    Radius.circular(radiusPill),
  );
}

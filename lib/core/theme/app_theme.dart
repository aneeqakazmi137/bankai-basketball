import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

/// Application theme configurations for Dark and Light modes.
///
/// Follows PRD section 12 and AGENTS.md design tokens. The theme is the
/// single source of truth for shape, type and color; widgets read from it.
abstract final class AppTheme {
  /// Dark Theme (Hero theme of BANKAI BASKETBALL).
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  /// Light Theme.
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? AppColors.marigold : AppColors.deepAubergine,
      onPrimary: isDark ? AppColors.darkOnPrimary : AppColors.lightOnPrimary,
      primaryContainer: isDark
          ? AppColors.darkSurfaceElevated
          : AppColors.lightSurfaceElevated,
      onPrimaryContainer: isDark
          ? AppColors.darkTextPrimary
          : AppColors.lightTextPrimary,
      secondary: isDark ? AppColors.iceSilver : AppColors.marigold,
      onSecondary: isDark ? AppColors.deepAubergine : AppColors.deepAubergine,
      secondaryContainer: isDark
          ? AppColors.paintWashDark
          : AppColors.paintWashLight,
      onSecondaryContainer: isDark
          ? AppColors.marigold
          : AppColors.deepAubergine,
      surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      onSurface: isDark
          ? AppColors.darkTextPrimary
          : AppColors.lightTextPrimary,
      surfaceContainerHighest: isDark
          ? AppColors.darkSurfaceElevated
          : AppColors.lightSurfaceElevated,
      onSurfaceVariant: isDark
          ? AppColors.darkTextSecondary
          : AppColors.lightTextSecondary,
      error: AppColors.error,
      onError: Colors.white,
      outline: isDark ? AppColors.darkOutline : AppColors.lightOutline,
      outlineVariant: isDark
          ? AppColors.courtLineDark
          : AppColors.courtLineLight,
      scrim: AppColors.scoreboard,
    );

    final textTheme = isDark
        ? AppTypography.darkTextTheme()
        : AppTypography.lightTextTheme();

    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.chalkFamily,
      scaffoldBackgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      colorScheme: colorScheme,
      textTheme: textTheme,
      splashColor: AppColors.marigold.withValues(alpha: 0.12),
      highlightColor: AppColors.marigold.withValues(alpha: 0.06),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.screenMarginHorizontal,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
          size: 22,
        ),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.roundedMd,
          side: BorderSide(
            color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
            width: 1,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.courtLineDark : AppColors.courtLineLight,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.marigold,
          foregroundColor: AppColors.deepAubergine,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.roundedMd,
          ),
          textStyle: AppTypography.button,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark
              ? AppColors.iceSilver
              : AppColors.deepAubergine,
          side: BorderSide(
            color: isDark
                ? AppColors.darkOutline
                : AppColors.deepAubergine.withValues(alpha: 0.35),
          ),
          minimumSize: const Size(double.infinity, 48),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.roundedMd,
          ),
          textStyle: AppTypography.button.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark
              ? AppColors.marigold
              : AppColors.deepAubergine,
          textStyle: AppTypography.button.copyWith(fontSize: 14),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: isDark ? AppColors.marigold : AppColors.deepAubergine,
        disabledColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        side: BorderSide(
          color: isDark ? AppColors.courtLineDark : AppColors.courtLineLight,
        ),
        shape: const StadiumBorder(),
        showCheckmark: true,
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        labelStyle: AppTypography.chipLabel.copyWith(
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: AppTypography.chipLabel.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: AppTypography.bodyMedium.copyWith(color: secondaryText),
        labelStyle: AppTypography.bodyMedium.copyWith(color: secondaryText),
        border: OutlineInputBorder(
          borderRadius: AppSpacing.roundedMd,
          borderSide: BorderSide(
            color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppSpacing.roundedMd,
          borderSide: BorderSide(
            color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.roundedMd,
          borderSide: const BorderSide(color: AppColors.marigold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppSpacing.roundedMd,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppSpacing.roundedMd,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.roundedHero,
        ),
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
        ),
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: secondaryText,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusHero),
          ),
        ),
        showDragHandle: true,
        dragHandleColor: isDark
            ? AppColors.darkOutline
            : AppColors.lightOutline,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.iceSilver : AppColors.deepAubergine,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: isDark ? AppColors.deepAubergine : Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppSpacing.roundedMd),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.marigold,
        linearTrackColor: AppColors.paintWashDark,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        indicatorColor: AppColors.marigold,
        elevation: 0,
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
              color: AppColors.darkOnPrimary,
              size: 22,
            );
          }
          return IconThemeData(color: secondaryText, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTypography.chipLabel.copyWith(
            color: selected
                ? (isDark ? AppColors.marigold : AppColors.deepAubergine)
                : secondaryText,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
    );
  }
}

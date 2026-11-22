import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';

/// Standard themed card container for BANKAI BASKETBALL.
class BankaiCard extends StatelessWidget {
  const BankaiCard({
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
    this.borderColor,
    this.backgroundColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final defaultBorder = isDark
        ? AppColors.darkOutline
        : AppColors.lightOutline;
    final defaultBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    final border = BorderSide(color: borderColor ?? defaultBorder, width: 1.0);

    final cardContent = Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? defaultBg,
        borderRadius: AppSpacing.roundedMd,
        border: Border.fromBorderSide(border),
      ),
      padding: padding,
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.roundedMd,
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

/// Featured Hero Card with gradient background and 20 dp radius.
///
/// Follows PRD section 12.5: Aubergine gradient with subtle Marigold accent, 20 dp radius.
class BankaiHeroCard extends StatelessWidget {
  const BankaiHeroCard({
    required this.child,
    this.padding = AppSpacing.heroPadding,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        borderRadius: AppSpacing.roundedHero,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4A1444), // Rich Aubergine
            Color(0xFF2A0B26), // Deep Dark Aubergine
          ],
        ),
        border: Border.all(
          color: AppColors.marigold.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: padding,
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.roundedHero,
          child: content,
        ),
      );
    }

    return content;
  }
}

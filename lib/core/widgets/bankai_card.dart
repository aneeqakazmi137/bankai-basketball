import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/widgets/bankai_court_lines.dart';

/// Standard themed panel for BANKAI BASKETBALL.
///
/// Panels sit on the court, so the border is a quiet chalk hairline rather
/// than a heavy floating outline. Use [backgroundColor] with
/// `AppColors.paintWashDark` to mark the "key" of a section.
class BankaiCard extends StatelessWidget {
  const BankaiCard({
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
    this.borderColor,
    this.backgroundColor,
    this.radius,
    this.accentColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;
  final BorderRadius? radius;

  /// Painted stripe on the leading edge, like the key of a court.
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final defaultBorder = isDark
        ? AppColors.darkOutline.withValues(alpha: 0.7)
        : AppColors.lightOutline;
    final defaultBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final shape = radius ?? AppSpacing.roundedMd;

    final panel = Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? defaultBg,
        borderRadius: shape,
        border: Border.all(color: borderColor ?? defaultBorder, width: 1),
      ),
      padding: padding,
      child: child,
    );

    final accent = accentColor;
    final cardContent = accent == null
        ? panel
        : ClipRRect(
            borderRadius: shape,
            child: Stack(
              children: [
                panel,
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: SizedBox(width: 4, child: ColoredBox(color: accent)),
                ),
              ],
            ),
          );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          splashColor: AppColors.marigold.withValues(alpha: 0.08),
          highlightColor: AppColors.marigold.withValues(alpha: 0.04),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

/// Featured hero surface: a slice of court under the lights.
///
/// Follows PRD section 12.5: aubergine gradient, diagonal marigold accent,
/// 20 dp radius. Court markings are painted behind the content.
class BankaiHeroCard extends StatelessWidget {
  const BankaiHeroCard({
    required this.child,
    this.padding = AppSpacing.heroPadding,
    this.onTap,
    this.imageAsset,
    this.imageAlignment = Alignment.center,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Optional local photograph painted behind the content.
  final String? imageAsset;
  final Alignment imageAlignment;

  @override
  Widget build(BuildContext context) {
    final content = ClipRRect(
      borderRadius: AppSpacing.roundedHero,
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF45113D),
                    Color(0xFF2A0B26),
                    Color(0xFF1B0619),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          if (imageAsset != null) ...[
            Positioned.fill(
              child: Image.asset(
                imageAsset!,
                fit: BoxFit.cover,
                alignment: imageAlignment,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.deepAubergine.withValues(alpha: 0.35),
                      AppColors.deepAubergine.withValues(alpha: 0.72),
                      AppColors.deepAubergine.withValues(alpha: 0.94),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ],
          Positioned.fill(
            child: BankaiCourtLines(
              lineColor: AppColors.iceSilver.withValues(alpha: 0.13),
              accentColor: AppColors.marigold,
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    final bordered = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppSpacing.roundedHero,
        border: Border.all(
          color: AppColors.marigold.withValues(alpha: 0.42),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: content,
    );

    final themed = Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.marigold,
          onPrimary: AppColors.deepAubergine,
          surface: Color(0xFF2A0B26),
          onSurface: AppColors.darkTextPrimary,
        ),
      ),
      child: bordered,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.roundedHero,
          child: themed,
        ),
      );
    }

    return themed;
  }
}

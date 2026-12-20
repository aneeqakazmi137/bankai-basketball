import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_photo.dart';
import 'package:bankai_basketball/features/onboarding/models/onboarding_options.dart';

/// Selectable card used on the position, weakness and focus steps.
///
/// The whole card is the touch target, the check mark says "selected", and a
/// marigold key stripe marks the active answer.
class OnboardingOptionCard extends StatelessWidget {
  const OnboardingOptionCard({
    required this.option,
    required this.selected,
    required this.onTap,
    this.compact = false,
    this.keyPrefix,
    this.photoAsset,
    super.key,
  });

  final OnboardingOption option;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;
  final String? keyPrefix;

  /// Optional local photo shown as the leading thumbnail.
  final String? photoAsset;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final borderColor = selected
        ? AppColors.marigold
        : (isDark ? AppColors.darkOutline : AppColors.lightOutline);
    final background = selected
        ? (isDark ? AppColors.paintWashDark : AppColors.paintWashLight)
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: keyPrefix == null ? null : Key('${keyPrefix}_${option.id}'),
          borderRadius: AppSpacing.roundedMd,
          onTap: onTap,
          child: AnimatedScale(
            scale: selected ? 1.012 : 1,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: compact ? AppSpacing.md : AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: background,
                borderRadius: AppSpacing.roundedMd,
                border: Border.all(
                  color: borderColor,
                  width: selected ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  if (photoAsset != null)
                    BankaiPhoto(
                      asset: photoAsset!,
                      width: compact ? 40 : 50,
                      height: compact ? 40 : 50,
                      borderRadius: AppSpacing.roundedSm,
                      scrimOpacity: 0.35,
                    )
                  else
                    Icon(
                      option.icon,
                      size: compact ? 20 : 22,
                      color: selected
                          ? AppColors.marigold
                          : (isDark
                                ? AppColors.iceSilver
                                : AppColors.deepAubergine),
                    ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.label,
                          style: AppTypography.titleSmall.copyWith(
                            color: primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          option.description,
                          style: AppTypography.bodySmall.copyWith(
                            color: secondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    selected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: selected ? AppColors.marigold : secondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact multi-select chip used for goals.
class OnboardingChoiceChip extends StatelessWidget {
  const OnboardingChoiceChip({
    required this.option,
    required this.selected,
    required this.onToggle,
    super.key,
  });

  final OnboardingOption option;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: AppSpacing.roundedPill,
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.marigold
                : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
            borderRadius: AppSpacing.roundedPill,
            border: Border.all(
              color: selected
                  ? AppColors.marigold
                  : (isDark ? AppColors.darkOutline : AppColors.lightOutline),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                option.icon,
                size: 15,
                color: selected ? AppColors.deepAubergine : primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                option.label,
                style: AppTypography.label.copyWith(
                  color: selected ? AppColors.deepAubergine : primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Step title plus the supporting sentence under it.
class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({
    required this.title,
    required this.supporting,
    super.key,
  });

  final String title;
  final String supporting;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xs),
        Text(
          supporting,
          style: AppTypography.bodyMedium.copyWith(color: secondary),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_images.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Card displaying a single basketball drill in the training library.
///
/// Built like a lineup entry: the drill name carries the weight, the meta
/// line runs on chalk dots, and the add control is a court marker.
class DrillCard extends ConsumerWidget {
  const DrillCard({required this.drill, super.key});

  final Drill drill;

  String _categoryLabel(String category) {
    return category.replaceAll('_', ' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final isSelected = ref
        .watch(workoutBuilderProvider)
        .any((item) => item.drill.id == drill.id);

    return BankaiCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      accentColor: isSelected ? AppColors.marigold : null,
      onTap: () {
        context.push('/train/drill/${drill.id}');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: AppSpacing.roundedSm,
                child: Image.asset(
                  AppImages.forCategory(drill.category),
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _categoryLabel(drill.category),
                      style: AppTypography.chipLabel.copyWith(
                        color: secondaryColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.9,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      drill.name,
                      style: AppTypography.titleMedium.copyWith(
                        color: primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _AddMarker(
                isSelected: isSelected,
                onTap: () {
                  ref.read(workoutBuilderProvider.notifier).toggleDrill(drill);
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _MetaLine(
                  items: [
                    drill.difficulty.toUpperCase(),
                    drill.formattedTarget,
                  ],
                  color: secondaryColor,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                drill.formattedDuration,
                style: AppTypography.titleSmall.copyWith(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.items, required this.color});

  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                '•',
                style: AppTypography.chipLabel.copyWith(color: color),
              ),
            ),
          Flexible(
            child: Text(
              items[index],
              style: AppTypography.chipLabel.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

class _AddMarker extends StatelessWidget {
  const _AddMarker({required this.isSelected, required this.onTap});

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Semantics(
      button: true,
      label: isSelected ? 'Remove from workout' : 'Add to workout',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? AppColors.marigold : Colors.transparent,
            border: Border.all(
              color: isSelected ? AppColors.marigold : idleColor,
              width: 1.2,
            ),
          ),
          child: Icon(
            isSelected ? Icons.check : Icons.add,
            size: 17,
            color: isSelected ? AppColors.deepAubergine : idleColor,
          ),
        ),
      ),
    );
  }
}

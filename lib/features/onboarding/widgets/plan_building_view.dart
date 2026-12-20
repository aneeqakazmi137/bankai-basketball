import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';

/// Branded loader shown while the local plan is generated.
///
/// [phase] and [progress] come from the real build steps, so the screen never
/// shows work that is not happening.
class PlanBuildingView extends StatefulWidget {
  const PlanBuildingView({
    required this.phase,
    required this.progress,
    super.key,
  });

  final int phase;
  final double progress;

  static const List<String> messages = [
    'Understanding your playing style...',
    'Analyzing your goals...',
    'Selecting suitable drills...',
    'Preparing your training plan...',
  ];

  @override
  State<PlanBuildingView> createState() => _PlanBuildingViewState();
}

class _PlanBuildingViewState extends State<PlanBuildingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final phase = widget.phase.clamp(0, PlanBuildingView.messages.length - 1);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: SizedBox(
            width: 132,
            height: 132,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 132,
                  height: 132,
                  child: CircularProgressIndicator(
                    value: widget.progress.clamp(0.0, 1.0),
                    strokeWidth: 3,
                    strokeCap: StrokeCap.round,
                    color: AppColors.marigold,
                    backgroundColor: isDark
                        ? AppColors.darkOutline
                        : AppColors.lightOutline,
                  ),
                ),
                AnimatedBuilder(
                  animation: _spin,
                  builder: (context, child) => Transform.rotate(
                    angle: reduceMotion ? 0 : _spin.value * 6.283,
                    child: child,
                  ),
                  child: const Icon(
                    Icons.sports_basketball,
                    size: 58,
                    color: AppColors.marigold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'BUILDING YOUR PLAN',
          textAlign: TextAlign.center,
          style: AppTypography.label.copyWith(
            color: AppColors.marigold,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 54,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              final offset = Tween<Offset>(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: offset, child: child),
              );
            },
            child: Text(
              PlanBuildingView.messages[phase],
              key: ValueKey<int>(phase),
              textAlign: TextAlign.center,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        BankaiProgressBar(progress: widget.progress, height: 6),
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(PlanBuildingView.messages.length, (index) {
            final isDone = index <= phase;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isDone ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: isDone
                    ? AppColors.marigold
                    : (isDark ? AppColors.darkOutline : AppColors.lightOutline),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Matching your answers to the BANKAI library on your device.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(color: secondary),
        ),
      ],
    );
  }
}

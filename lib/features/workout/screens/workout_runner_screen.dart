import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';
import 'package:bankai_basketball/features/workout/domain/workout_execution_state.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';
import 'package:bankai_basketball/features/workout/widgets/runner_progress_bar.dart';
import 'package:bankai_basketball/features/workout/widgets/runner_rest_view.dart';
import 'package:bankai_basketball/features/workout/widgets/runner_timer_display.dart';
import 'package:bankai_basketball/features/workout/widgets/shooting_log_sheet.dart';
import 'package:bankai_basketball/features/workout/widgets/workout_end_dialog.dart';
import 'package:bankai_basketball/features/workout/widgets/workout_modify_sheet.dart';

/// Full-screen workout runner screen.
///
/// Follows PRD section 11.6 and 14.3.
class WorkoutRunnerScreen extends ConsumerStatefulWidget {
  const WorkoutRunnerScreen({super.key});

  @override
  ConsumerState<WorkoutRunnerScreen> createState() =>
      _WorkoutRunnerScreenState();
}

class _WorkoutRunnerScreenState extends ConsumerState<WorkoutRunnerScreen>
    with WidgetsBindingObserver {
  WakelockToggleCallback? _wakelockToggle;
  bool _navigatedToSummary = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wakelockToggle = ref.read(wakelockToggleProvider);
    _setWakelock(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setWakelock(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      final runnerState = ref.read(workoutRunnerProvider);
      if (runnerState != null &&
          (runnerState.phase == WorkoutPhase.drillActive ||
              runnerState.phase == WorkoutPhase.resting)) {
        ref.read(workoutRunnerProvider.notifier).pause();
      }
      _setWakelock(false);
    } else if (state == AppLifecycleState.resumed) {
      final runnerState = ref.read(workoutRunnerProvider);
      if (runnerState != null && runnerState.phase != WorkoutPhase.finished) {
        _setWakelock(true);
      }
    }
  }

  void _setWakelock(bool enabled) {
    final toggle = _wakelockToggle;
    if (toggle == null) return;
    unawaited(Future.value(toggle(enabled)));
  }

  void _showEndDialog(BuildContext context) {
    final state = ref.read(workoutRunnerProvider);
    if (state == null) {
      context.pop();
      return;
    }

    final hasCompletedDrills = state.results.any((r) => r.isCompleted);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return WorkoutEndDialog(
          canSaveProgress: hasCompletedDrills,
          onKeepGoing: () {},
          onSaveProgress: () {
            _setWakelock(false);
            ref
                .read(workoutRunnerProvider.notifier)
                .endWorkout(saveProgress: true);
            if (context.mounted) {
              _navigatedToSummary = true;
              context.go('/workout/summary');
            }
          },
          onDiscard: () {
            _setWakelock(false);
            ref
                .read(workoutRunnerProvider.notifier)
                .endWorkout(saveProgress: false);
            ref.read(workoutRunnerProvider.notifier).clear();
            if (context.mounted) {
              context.pop();
            }
          },
        );
      },
    );
  }

  void _showModifySheet(BuildContext context) {
    final state = ref.read(workoutRunnerProvider);
    final item = state?.currentItem;
    if (item == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return WorkoutModifySheet(
          item: item,
          onSave: (newSets, newTarget) {
            ref
                .read(workoutRunnerProvider.notifier)
                .modifyCurrentDrill(newSets, newTarget);
          },
        );
      },
    );
  }

  Future<void> _handleCompleteSet(
    BuildContext context,
    WorkoutExecutionState state,
    WorkoutItem item,
  ) async {
    if (item.drill.tracking == 'makes') {
      final result = await showModalBottomSheet<ShootingLogResult?>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) =>
            ShootingLogSheet(item: item, currentSet: state.currentSet),
      );
      if (!mounted) return;
      ref
          .read(workoutRunnerProvider.notifier)
          .completeSet(makes: result?.makes, attempts: result?.attempts);
      return;
    }

    ref.read(workoutRunnerProvider.notifier).completeSet();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutRunnerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (state == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No workout is currently active.'),
              const SizedBox(height: AppSpacing.md),
              BankaiPrimaryButton(
                label: 'RETURN TO TRAIN',
                onPressed: () => context.go('/train'),
              ),
            ],
          ),
        ),
      );
    }

    // Auto-navigate to summary when finished
    if (state.phase == WorkoutPhase.finished &&
        state.sessionResult != null &&
        !_navigatedToSummary) {
      _navigatedToSummary = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setWakelock(false);
        if (mounted) {
          context.go('/workout/summary');
        }
      });
    }

    final currentItem = state.currentItem;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showEndDialog(context);
        }
      },
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _showEndDialog(context),
          ),
          title: Text(
            state.workout.name.toUpperCase(),
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          actions: [
            if (state.phase == WorkoutPhase.drillActive ||
                state.phase == WorkoutPhase.resting ||
                state.phase == WorkoutPhase.paused)
              IconButton(
                icon: Icon(
                  state.phase == WorkoutPhase.paused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  color: AppColors.marigold,
                  size: 28,
                ),
                onPressed: () {
                  if (state.phase == WorkoutPhase.paused) {
                    ref.read(workoutRunnerProvider.notifier).resume();
                  } else {
                    ref.read(workoutRunnerProvider.notifier).pause();
                  }
                },
              ),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Column(
                children: [
                  // 1. Top Segmented Progress Bar
                  RunnerProgressBar(
                    totalDrills: state.drillItems.length,
                    currentDrillIndex: state.currentDrillIndex,
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  // 2. Main Content based on Phase
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _buildPhaseContent(
                        context,
                        state,
                        currentItem,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseContent(
    BuildContext context,
    WorkoutExecutionState state,
    WorkoutItem? currentItem,
  ) {
    if (state.phase == WorkoutPhase.preview) {
      return _buildPreviewView(context, state);
    }

    if (state.phase == WorkoutPhase.resting) {
      return RunnerRestView(
        restTargetEndTime: state.restTargetEndTime,
        nextItem: state.currentItem,
        onAdd15Seconds: () =>
            ref.read(workoutRunnerProvider.notifier).addRest(15),
        onSkipRest: () => ref.read(workoutRunnerProvider.notifier).skipRest(),
      );
    }

    if (state.phase == WorkoutPhase.paused) {
      return _buildPausedView(context, state);
    }

    // Active Drill View
    if (currentItem == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return _buildActiveDrillView(context, state, currentItem);
  }

  Widget _buildPreviewView(
    BuildContext context,
    WorkoutExecutionState state,
  ) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.marigold.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sports_basketball,
              size: 64,
              color: AppColors.marigold,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            state.workout.name,
            style: AppTypography.headline.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${state.drillItems.length} Drills • ~${state.workout.estimatedMinutes} Minutes',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.marigold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            state.workout.description,
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          BankaiPrimaryButton(
            label: 'BEGIN WORKOUT',
            icon: Icons.play_arrow_rounded,
            onPressed: () {
              ref.read(workoutRunnerProvider.notifier).start();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPausedView(
    BuildContext context,
    WorkoutExecutionState state,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.pause_circle_filled_rounded,
              size: 80,
              color: AppColors.marigold,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'WORKOUT PAUSED',
              style: AppTypography.headline.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Take a breath. Timers are held in place.',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xxl),
            BankaiPrimaryButton(
              label: 'RESUME WORKOUT',
              icon: Icons.play_arrow_rounded,
              onPressed: () {
                ref.read(workoutRunnerProvider.notifier).resume();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            BankaiSecondaryButton(
              label: 'END WORKOUT',
              icon: Icons.stop_rounded,
              onPressed: () => _showEndDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveDrillView(
    BuildContext context,
    WorkoutExecutionState state,
    WorkoutItem item,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTimed = item.drill.type == 'timed';
    final tracksMakes = item.drill.tracking == 'makes';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenMarginHorizontal,
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.sm),

          // Set & Drill Info Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.marigold,
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: Text(
                  'SET ${state.currentSet} OF ${item.sets}',
                  style: AppTypography.chipLabel.copyWith(
                    color: AppColors.deepAubergine,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              BankaiChip(
                label: item.drill.category.replaceAll('_', ' ').toUpperCase(),
                variant: BankaiChipVariant.category,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Drill Title
          Text(
            item.drill.name,
            style: AppTypography.headline.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),

          if (tracksMakes) ...[
            const SizedBox(height: AppSpacing.xs),
            BankaiChip(
              label: state.currentDrillAttempts > 0
                  ? 'SHOOTING: ${state.currentDrillMakes}/${state.currentDrillAttempts} MADE'
                  : 'TRACKING SHOTS (MAKES / ATTEMPTS)',
              variant: BankaiChipVariant.intermediate,
            ),
          ],

          const Spacer(),

          // Big Timer or Target Display
          RunnerTimerDisplay(
            item: item,
            isTimedSetRunning: state.isTimedSetRunning,
            targetEndTime: state.setTargetEndTime,
          ),

          const Spacer(),

          // Collapsible Coaching Tips Card
          BankaiCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: AppColors.marigold,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    item.drill.coachingTips.isNotEmpty
                        ? item.drill.coachingTips.first
                        : item.drill.description,
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Action Controls
          if (isTimed) ...[
            if (!state.isTimedSetRunning)
              BankaiPrimaryButton(
                label: 'START SET',
                icon: Icons.play_arrow_rounded,
                onPressed: () {
                  ref.read(workoutRunnerProvider.notifier).startTimedSet();
                },
              )
            else
              BankaiPrimaryButton(
                label: tracksMakes ? 'LOG SHOTS & COMPLETE' : 'COMPLETE SET EARLY',
                icon: Icons.check,
                onPressed: () => _handleCompleteSet(context, state, item),
              ),
          ] else ...[
            BankaiPrimaryButton(
              label: tracksMakes ? 'LOG SHOTS & FINISH SET' : 'SET DONE',
              icon: Icons.check_circle_outline,
              onPressed: () => _handleCompleteSet(context, state, item),
            ),
          ],

          const SizedBox(height: AppSpacing.sm),

          // Secondary Controls: Skip Drill and Modify Drill
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () {
                    ref.read(workoutRunnerProvider.notifier).skipDrill();
                  },
                  icon: const Icon(Icons.skip_next, size: 18),
                  label: const Text('SKIP DRILL'),
                  style: TextButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _showModifySheet(context),
                  icon: const Icon(Icons.tune, size: 18),
                  label: const Text('MODIFY'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.marigold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

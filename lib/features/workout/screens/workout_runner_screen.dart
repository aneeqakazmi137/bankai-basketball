import 'dart:async';

import 'package:material_ui/material_ui.dart';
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
          toolbarHeight: 68,
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _showEndDialog(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.marigold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'IN SESSION',
                    style: AppTypography.chipLabel.copyWith(
                      color: AppColors.marigold,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
              Text(
                state.workout.name.toUpperCase(),
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [
            if (state.phase == WorkoutPhase.drillActive ||
                state.phase == WorkoutPhase.resting ||
                state.phase == WorkoutPhase.paused)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: _PauseToggle(
                  isPaused: state.phase == WorkoutPhase.paused,
                  onPressed: () {
                    if (state.phase == WorkoutPhase.paused) {
                      ref.read(workoutRunnerProvider.notifier).resume();
                    } else {
                      ref.read(workoutRunnerProvider.notifier).pause();
                    }
                  },
                ),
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
                      child: _buildPhaseContent(context, state, currentItem),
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

  Widget _buildPreviewView(BuildContext context, WorkoutExecutionState state) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BankaiHeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEXT SESSION',
                  style: AppTypography.chipLabel.copyWith(
                    color: AppColors.marigold,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  state.workout.name,
                  style: AppTypography.headline.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${state.drillItems.length}',
                      style: AppTypography.statNumber.copyWith(
                        color: AppColors.marigold,
                        fontSize: 30,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'DRILLS',
                      style: AppTypography.chipLabel.copyWith(
                        color: AppColors.iceSilver.withValues(alpha: 0.72),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Container(
                      width: 1,
                      height: 14,
                      color: AppColors.courtLineDark,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      '~${state.workout.estimatedMinutes} MIN',
                      style: AppTypography.chipLabel.copyWith(
                        color: AppColors.iceSilver.withValues(alpha: 0.72),
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  state.workout.description,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.iceSilver.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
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

  Widget _buildPausedView(BuildContext context, WorkoutExecutionState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              decoration: BoxDecoration(
                color: AppColors.scoreboard,
                borderRadius: AppSpacing.roundedMd,
                border: Border.all(
                  color: AppColors.marigold.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.pause_rounded,
                    size: 40,
                    color: AppColors.marigold,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'WORKOUT PAUSED',
                    style: AppTypography.scoreboardNumber.copyWith(
                      color: AppColors.darkTextPrimary,
                      fontSize: 40,
                      letterSpacing: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'TIMERS HELD',
                    style: AppTypography.chipLabel.copyWith(
                      color: AppColors.marigold,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Take a breath. Timers are held in place.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.sm),

          // Set plate & category marker
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.marigold,
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: Text(
                  'SET ${state.currentSet} OF ${item.sets}',
                  style: AppTypography.chipLabel.copyWith(
                    color: AppColors.deepAubergine,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                item.drill.category.replaceAll('_', ' ').toUpperCase(),
                style: AppTypography.chipLabel.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Drill Title
          Text(
            item.drill.name,
            style: AppTypography.headline.copyWith(fontSize: 30),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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

          // Scoreboard readout: countdown or target
          RunnerTimerDisplay(
            item: item,
            isTimedSetRunning: state.isTimedSetRunning,
            targetEndTime: state.setTargetEndTime,
          ),

          const Spacer(),

          // Coaching cue on an open baseline
          _CoachingCue(
            text: item.drill.coachingTips.isNotEmpty
                ? item.drill.coachingTips.first
                : item.drill.description,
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
                label: tracksMakes
                    ? 'LOG SHOTS & COMPLETE'
                    : 'COMPLETE SET EARLY',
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

          const SizedBox(height: AppSpacing.xs),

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
                    textStyle: AppTypography.label.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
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
                    textStyle: AppTypography.label.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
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

/// Square hairline control in the app bar: marigold glyph, no chrome.
class _PauseToggle extends StatelessWidget {
  const _PauseToggle({required this.isPaused, required this.onPressed});

  final bool isPaused;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: 40,
      height: 40,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppSpacing.roundedSm,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppSpacing.roundedSm,
              border: Border.all(
                color: isDark
                    ? AppColors.courtLineDark
                    : AppColors.courtLineLight,
              ),
            ),
            child: Icon(
              isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              color: AppColors.marigold,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// A coaching cue written on the floor: marigold tick, then the note.
class _CoachingCue extends StatelessWidget {
  const _CoachingCue({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3,
          height: 34,
          color: AppColors.marigold.withValues(alpha: 0.7),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              fontStyle: FontStyle.italic,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

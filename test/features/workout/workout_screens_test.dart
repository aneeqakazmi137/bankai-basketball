import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/theme/app_theme.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';
import 'package:bankai_basketball/features/workout/domain/workout_execution_state.dart';
import 'package:bankai_basketball/features/workout/domain/workout_summary_extras.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';
import 'package:bankai_basketball/features/workout/screens/workout_runner_screen.dart';
import 'package:bankai_basketball/features/workout/screens/workout_summary_screen.dart';

void main() {
  const shootingDrill = Drill(
    id: 'sh_spot',
    name: '5-Spot Shooting',
    category: 'shooting',
    description: 'Catch and shoot across 5 spots',
    difficulty: 'beginner',
    type: 'reps',
    tracking: 'makes',
    reps: 10,
    sets: 2,
    restSeconds: 20,
  );

  const handleDrill = Drill(
    id: 'bh_pound',
    name: 'Pound Dribble',
    category: 'ball_handling',
    description: 'Low hard pound dribbles',
    difficulty: 'beginner',
    type: 'timed',
    durationSeconds: 30,
    sets: 1,
    restSeconds: 15,
  );

  const shootingWorkout = Workout(
    id: 'w_shoot',
    name: 'Sharp Shooter',
    description: 'Dial in form and accuracy',
    primaryCategory: 'shooting',
    difficulty: 'beginner',
    items: [
      WorkoutItem(
        drill: shootingDrill,
        sets: 2,
        reps: 10,
        restBetweenSetsSeconds: 20,
        restAfterSeconds: 30,
      ),
    ],
  );

  const timedWorkout = Workout(
    id: 'w_handle',
    name: 'Handle Lab',
    description: 'Ball control work',
    primaryCategory: 'ball_handling',
    difficulty: 'beginner',
    items: [
      WorkoutItem(
        drill: handleDrill,
        sets: 1,
        durationSeconds: 30,
        restBetweenSetsSeconds: 15,
        restAfterSeconds: 30,
      ),
    ],
  );

  Widget buildTestApp({
    required ProviderContainer container,
    String initialLocation = '/workout/runner',
  }) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('HOME_DESTINATION'))),
        ),
        GoRoute(
          path: '/train',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('TRAIN_DESTINATION'))),
        ),
        GoRoute(
          path: '/workout/runner',
          builder: (context, state) => const WorkoutRunnerScreen(),
        ),
        GoRoute(
          path: '/workout/summary',
          builder: (context, state) => const WorkoutSummaryScreen(),
        ),
      ],
    );

    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.darkTheme,
        routerConfig: router,
      ),
    );
  }

  group('WorkoutRunnerScreen Widget & Provider Hook Tests', () {
    testWidgets(
      'opens ShootingLogSheet for tracking == makes, clamps makes <= attempts, and logs set',
      (tester) async {
        final savedSnapshots = <Map<String, dynamic>>[];
        final container = ProviderContainer(
          overrides: [
            activeSessionSaveHookProvider.overrideWithValue(
              (state) => savedSnapshots.add(state.toSnapshotJson()),
            ),
          ],
        );
        addTearDown(container.dispose);

        container
            .read(workoutRunnerProvider.notifier)
            .initializeWorkout(shootingWorkout);
        container.read(workoutRunnerProvider.notifier).start();

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        expect(find.text('TRACKING SHOTS (MAKES / ATTEMPTS)'), findsOneWidget);
        expect(find.text('LOG SHOTS & FINISH SET'), findsOneWidget);

        await tester.tap(find.text('LOG SHOTS & FINISH SET'));
        await tester.pumpAndSettle();

        // Modal should open with default 0/10 (0%)
        expect(find.text('LOG SHOOTING SET 1/2'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);

        // Increment makes by +5 then +1 -> 6/10 (60%)
        await tester.tap(find.text('+5').first);
        await tester.pump();
        await tester.tap(find.byKey(const Key('shooting_makes_inc')));
        await tester.pump();

        expect(find.text('6'), findsWidgets);
        expect(find.text('60%'), findsOneWidget);

        // Decrement attempts below makes -> makes should clamp cleanly
        for (var i = 0; i < 5; i++) {
          await tester.tap(find.byKey(const Key('shooting_attempts_dec')));
          await tester.pump();
        }
        expect(find.text('100%'), findsOneWidget);

        // Submit shooting log
        await tester.tap(find.byKey(const Key('shooting_log_submit')));
        await tester.pumpAndSettle();

        final state = container.read(workoutRunnerProvider);
        expect(state, isNotNull);
        expect(state!.phase, WorkoutPhase.resting);
        expect(state.currentDrillMakes, 5);
        expect(state.currentDrillAttempts, 5);
        expect(savedSnapshots, isNotEmpty);

        // Clean up timer before test ends
        container.read(workoutRunnerProvider.notifier).clear();
      },
    );

    testWidgets(
      'WidgetsBindingObserver auto-pauses on paused/inactive and toggles wakelock hook',
      (tester) async {
        final wakelockEvents = <bool>[];
        final container = ProviderContainer(
          overrides: [
            wakelockToggleProvider.overrideWithValue(
              (enabled) => wakelockEvents.add(enabled),
            ),
          ],
        );
        addTearDown(container.dispose);

        container
            .read(workoutRunnerProvider.notifier)
            .initializeWorkout(timedWorkout);
        container.read(workoutRunnerProvider.notifier).start();

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        // Wakelock enabled on screen mount
        expect(wakelockEvents.last, isTrue);
        expect(
          container.read(workoutRunnerProvider)!.phase,
          WorkoutPhase.drillActive,
        );

        // App moves to inactive -> auto-pause & wakelock off
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pumpAndSettle();

        expect(
          container.read(workoutRunnerProvider)!.phase,
          WorkoutPhase.paused,
        );
        expect(find.text('WORKOUT PAUSED'), findsOneWidget);
        expect(wakelockEvents.last, isFalse);

        // Resume workout manually, then test AppLifecycleState.paused
        container.read(workoutRunnerProvider.notifier).resume();
        await tester.pumpAndSettle();
        expect(
          container.read(workoutRunnerProvider)!.phase,
          WorkoutPhase.drillActive,
        );

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pumpAndSettle();
        expect(
          container.read(workoutRunnerProvider)!.phase,
          WorkoutPhase.paused,
        );
        expect(wakelockEvents.last, isFalse);

        // Resumed lifecycle re-enables wakelock while session is open
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(wakelockEvents.last, isTrue);

        container.read(workoutRunnerProvider.notifier).clear();
      },
    );

    testWidgets(
      'completion clears active snapshot, fires completion hook, and restoreFromSnapshot resumes paused state',
      (tester) async {
        var clearedCount = 0;
        WorkoutSessionResult? completedResult;

        final container = ProviderContainer(
          overrides: [
            activeSessionClearHookProvider.overrideWithValue(
              () => clearedCount++,
            ),
            workoutCompleteHookProvider.overrideWithValue((result) {
              completedResult = result;
              return const WorkoutSummaryExtras(
                xpBreakdown: XpBreakdownData(
                  drillXp: 10,
                  completionBonus: 20,
                  timeBonus: 1,
                  streakBonus: 4,
                  rawTotalXp: 35,
                  awardedXp: 35,
                ),
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(workoutRunnerProvider.notifier);
        notifier.initializeWorkout(timedWorkout);
        notifier.start();
        final snapshot = container
            .read(workoutRunnerProvider)!
            .toSnapshotJson();

        notifier.clear();
        expect(clearedCount, 1);

        final restored = notifier.restoreFromSnapshot(snapshot);
        expect(restored, isTrue);
        expect(
          container.read(workoutRunnerProvider)!.phase,
          WorkoutPhase.paused,
        );

        notifier.resume();
        notifier.completeSet();

        final finished = container.read(workoutRunnerProvider)!;
        expect(finished.phase, WorkoutPhase.finished);
        expect(completedResult, isNotNull);
        expect(finished.summaryExtras?.xpBreakdown.awardedXp, 35);
        expect(clearedCount, 2);
      },
    );
  });

  group('WorkoutSummaryScreen Widget Tests', () {
    testWidgets(
      'renders full XP breakdown, daily cap notice, skippable level-up banner, challenge updates, achievements, and single exit to /home',
      (tester) async {
        const extras = WorkoutSummaryExtras(
          xpBreakdown: XpBreakdownData(
            drillXp: 20,
            completionBonus: 20,
            timeBonus: 5,
            streakBonus: 6,
            rawTotalXp: 51,
            awardedXp: 30,
            wasDailyCapReached: true,
            dailyCapRemaining: 0,
          ),
          levelUp: LevelUpInfo(
            previousLevel: 1,
            newLevel: 2,
            newRankTitle: 'Awakened',
          ),
          challengeUpdates: [
            ChallengeProgressUpdate(
              challengeId: 'daily_shots',
              title: 'Make 25 Perimeter Shots',
              previousProgress: 10,
              newProgress: 25,
              target: 25,
              isCompleted: true,
              rewardXp: 40,
            ),
          ],
          unlockedAchievements: [
            UnlockedAchievementInfo(
              id: 'first_blood',
              title: 'First Blood',
              description: 'Complete your first workout session.',
              rewardXp: 25,
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [
            workoutCompleteHookProvider.overrideWithValue((_) => extras),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(workoutRunnerProvider.notifier);
        notifier.initializeWorkout(shootingWorkout);
        notifier.start();
        notifier.completeSet(makes: 8, attempts: 10);
        notifier.skipRest();
        notifier.completeSet(makes: 7, attempts: 10);

        await tester.pumpWidget(
          buildTestApp(
            container: container,
            initialLocation: '/workout/summary',
          ),
        );
        // Pump slightly into the 1.2s animation without settling completely
        await tester.pump(const Duration(milliseconds: 200));

        // Level-up celebration banner with SKIP action while animating
        expect(find.byKey(const Key('level_up_banner')), findsOneWidget);
        expect(find.text('LEVEL UP! • AWAKENED'), findsOneWidget);
        expect(find.text('LVL 1 → LVL 2'), findsOneWidget);
        expect(find.byKey(const Key('level_up_skip_button')), findsOneWidget);

        // Tap SKIP to finish celebration animation immediately
        await tester.tap(find.byKey(const Key('level_up_skip_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('level_up_skip_button')), findsNothing);

        // Full XP breakdown + daily cap notice
        expect(find.text('+20 XP'), findsWidgets);
        expect(find.text('+5 XP'), findsOneWidget);
        expect(find.text('+6 XP'), findsOneWidget);
        expect(find.byKey(const Key('summary_total_xp')), findsOneWidget);
        expect(
          find.byKey(const Key('summary_daily_cap_notice')),
          findsOneWidget,
        );

        // Challenge progress & newly unlocked achievements
        await tester.scrollUntilVisible(
          find.text('Make 25 Perimeter Shots'),
          200,
        );
        expect(find.text('Make 25 Perimeter Shots'), findsOneWidget);
        expect(find.text('COMPLETED +40 XP'), findsOneWidget);

        await tester.scrollUntilVisible(find.text('First Blood'), 200);
        expect(find.text('First Blood'), findsOneWidget);

        // Shooting stats in drill summary
        await tester.scrollUntilVisible(find.text('5-Spot Shooting'), 200);
        expect(find.textContaining('15/20 (75%)'), findsOneWidget);

        // Single exit action clears runner state and returns to /home
        await tester.tap(find.byKey(const Key('summary_done_button')));
        await tester.pumpAndSettle();

        expect(container.read(workoutRunnerProvider), isNull);
        expect(find.text('HOME_DESTINATION'), findsOneWidget);
      },
    );

    testWidgets(
      'renders fallback XP breakdown when no completion hook is attached',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(workoutRunnerProvider.notifier);
        notifier.initializeWorkout(timedWorkout);
        notifier.start();
        notifier.completeSet();

        await tester.pumpWidget(
          buildTestApp(
            container: container,
            initialLocation: '/workout/summary',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('XP BREAKDOWN'), findsOneWidget);
        expect(find.byKey(const Key('summary_total_xp')), findsOneWidget);
        expect(find.byKey(const Key('summary_daily_cap_notice')), findsNothing);
        expect(find.byKey(const Key('level_up_banner')), findsNothing);
      },
    );
  });
}

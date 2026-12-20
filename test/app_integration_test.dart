import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bankai_basketball/app/app.dart';
import 'package:bankai_basketball/app/app_providers.dart';
import 'package:bankai_basketball/data/db/app_database.dart';
import 'package:bankai_basketball/domain/models/drill_result.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';
import 'package:bankai_basketball/features/challenges/providers/challenges_providers.dart';
import 'package:bankai_basketball/features/home/providers/home_providers.dart';
import 'package:bankai_basketball/features/onboarding/screens/onboarding_screen.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/progress/providers/progress_providers.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';

void main() {
  testWidgets(
    'Root integration: onboarding redirect, Drift profile persistence, and WorkoutCompletionService update dashboard & analytics',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildAppProviderOverrides(db).cast(),
          child: const BankaiApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. No profile yet -> redirected to OnboardingScreen
      expect(find.byType(OnboardingScreen), findsOneWidget);

      // 2. Complete onboarding -> creates profile in Drift and redirects to Home
      await tester.tap(find.byKey(const Key('onboarding_get_started_btn')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('onboarding_username_field')),
        'Kurosaki',
      );
      await tester.tap(find.byKey(const Key('onboarding_next_btn')));
      await tester.pumpAndSettle();

      // Position step
      await tester.tap(find.byKey(const Key('position_chip_PG')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_next_btn')));
      await tester.pumpAndSettle();

      // Goals step
      await tester.tap(find.byKey(const Key('goal_chip_finishing')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_next_btn')));
      await tester.pumpAndSettle();

      // Weakness step
      await tester.tap(find.byKey(const Key('weakness_option_poor_finishing')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_next_btn')));
      await tester.pumpAndSettle();

      // Focus step -> build the plan
      await tester.tap(find.byKey(const Key('onboarding_complete_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Your plan, Kurosaki'), findsOneWidget);
      await tester.tap(find.byKey(const Key('onboarding_start_training_btn')));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.text('Kurosaki'), findsOneWidget);
      expect(find.text('LEVEL 1 • SEALED'), findsOneWidget);

      final containerForProfile = ProviderScope.containerOf(
        tester.element(find.byType(BankaiApp)),
      );
      final savedProfile = await containerForProfile.read(
        profileProvider.future,
      );
      expect(savedProfile?.position, 'PG');
      expect(savedProfile?.weaknesses, ['poor_finishing']);
      expect(savedProfile?.trainingGoals, contains('finishing'));

      // 3. Complete a workout via WorkoutCompletionService & hook
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BankaiApp)),
      );
      final now = DateTime.now();
      final result = WorkoutSessionResult(
        workoutId: 'wk_test',
        workoutName: 'Integration Guard Lab',
        category: 'ball_handling',
        startTime: now.subtract(const Duration(minutes: 10)),
        endTime: now,
        totalActiveSeconds: 480,
        isPartial: false,
        drillResults: const [
          DrillResult(
            drillId: 'bh_two_ball_pound',
            drillName: 'Two-Ball Pound Dribble',
            category: 'ball_handling',
            plannedSets: 3,
            actualSets: 3,
            plannedTarget: 30,
            actualTarget: 30,
            activeSeconds: 240,
            isCompleted: true,
          ),
          DrillResult(
            drillId: 'bh_crossover_series',
            drillName: 'Crossover & Combo Series',
            category: 'ball_handling',
            plannedSets: 3,
            actualSets: 3,
            plannedTarget: 30,
            actualTarget: 30,
            activeSeconds: 240,
            isCompleted: true,
          ),
        ],
      );

      final hook = container.read(workoutCompleteHookProvider)!;
      final extras = await hook(result);
      expect(extras, isNotNull);
      expect(extras!.xpBreakdown.awardedXp, greaterThan(0));

      await tester.pumpAndSettle();

      final homeData = await container.read(homeDashboardProvider.future);
      expect(homeData.totalXp, greaterThan(0));
      expect(homeData.recentSessions.length, 1);

      final challengesState = await container.read(challengesProvider.future);
      expect(
        challengesState.active.length + challengesState.completed.length,
        greaterThanOrEqualTo(2),
      );

      final progressData = await container.read(
        progressAnalyticsProvider.future,
      );
      expect(progressData.totalWorkouts, 1);

      // 4. Theme mode persists via ProfileNotifier
      await container.read(profileProvider.notifier).setThemeMode('dark');
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.dark);
    },
  );
}

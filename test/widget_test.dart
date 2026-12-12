import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/app/app.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';

void main() {
  testWidgets(
    'BankaiApp displays Home screen, 5-tab navigation, and Train library flow',
    (WidgetTester tester) async {
      // Standard phone test viewport (540 x 1200 logical pixels)
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const ProviderScope(child: BankaiApp()));
      await tester.pumpAndSettle();

      // 1. Verify Home Header and Level/XP section
      expect(find.text(AppStrings.greetingMorning), findsOneWidget);
      expect(find.text(AppStrings.defaultPlayerName), findsOneWidget);
      expect(find.text('LEVEL 3 • SEALED'), findsOneWidget);
      expect(find.text('180 / 250 XP'), findsOneWidget);

      // 2. Verify Today's Workout Featured Hero Card
      expect(find.text(AppStrings.sectionTodayWorkout), findsOneWidget);
      expect(find.text(AppStrings.sampleWorkoutTitle), findsOneWidget);
      expect(find.text(AppStrings.startWorkout), findsOneWidget);

      // 3. Verify Training Summary stats
      expect(find.text(AppStrings.sectionTrainingSummary), findsOneWidget);
      expect(find.text('420'), findsOneWidget);
      expect(find.text(AppStrings.statTotalXp.toUpperCase()), findsOneWidget);

      // 4. Navigate to the Train Tab
      await tester.tap(find.text(AppStrings.navTrain));
      await tester.pumpAndSettle();

      // 5. Verify Train Screen elements
      expect(find.text(AppStrings.trainTitle), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget); // Search bar
      expect(find.text('ALL'), findsWidgets);
      expect(find.text('SHOOTING'), findsWidgets);
      expect(find.text('BALL HANDLING'), findsWidgets);

      // Verify drill cards are rendered
      expect(find.text('Two-Ball Pound Dribble'), findsOneWidget);

      // 6. Test Category Filter
      await tester.tap(find.text('SHOOTING').first);
      await tester.pumpAndSettle();
      expect(find.text('One-Hand Form Shooting'), findsOneWidget);
      expect(
        find.text('Two-Ball Pound Dribble'),
        findsNothing,
      ); // Filtered out!

      // Reset filter back to ALL
      await tester.tap(find.text('ALL').first);
      await tester.pumpAndSettle();
      expect(find.text('Two-Ball Pound Dribble'), findsOneWidget);

      // 7. Test Search Bar filtering
      await tester.enterText(find.byType(TextField), 'Mikan');
      await tester.pumpAndSettle();
      expect(find.text('Classic Mikan Drill'), findsOneWidget);
      expect(find.text('Two-Ball Pound Dribble'), findsNothing);

      // Clear search
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();
      expect(find.text('Two-Ball Pound Dribble'), findsOneWidget);

      // 8. Open Drill Detail Screen
      await tester.tap(find.text('Two-Ball Pound Dribble'));
      await tester.pumpAndSettle();

      // Verify Drill Detail Screen contents
      expect(find.text('STEP-BY-STEP INSTRUCTIONS'), findsOneWidget);
      expect(find.text('ADD TO BUILDER'), findsOneWidget);
      expect(find.text('START DRILL'), findsOneWidget);

      // 9. Add drill to Workout Builder from detail screen
      await tester.tap(find.text('ADD TO BUILDER'));
      await tester.pumpAndSettle();
      expect(find.text('IN WORKOUT BUILDER'), findsOneWidget);

      // 10. Pop back to Train tab
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Verify floating Workout Builder bottom bar is now visible
      expect(find.text('BUILD WORKOUT'), findsOneWidget);

      // 11. Open Workout Builder Sheet
      await tester.tap(find.text('BUILD WORKOUT'));
      await tester.pumpAndSettle();
      expect(find.text('CUSTOM WORKOUT BUILDER'), findsOneWidget);
      expect(find.text('START WORKOUT (1 DRILLS)'), findsOneWidget);

      // Launch Workout Runner
      await tester.tap(find.text('START WORKOUT (1 DRILLS)'));
      await tester.pumpAndSettle();

      // Verify Runner Preview & Start
      expect(find.text('BEGIN WORKOUT'), findsOneWidget);
      await tester.tap(find.text('BEGIN WORKOUT'));
      await tester.pumpAndSettle();

      // Verify Active Drill in Runner
      expect(find.text('SET 1 OF 3'), findsOneWidget);
      expect(find.text('START SET'), findsOneWidget);

      // Exit Runner via Close Dialog -> Discard
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('End Workout Early?'), findsOneWidget);
      await tester.tap(find.text('DISCARD WORKOUT'));
      await tester.pumpAndSettle();

      // 12. Verify other tabs still navigate cleanly
      await tester.tap(find.text(AppStrings.navChallenges));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.challengesTitle), findsWidgets);

      await tester.tap(find.text(AppStrings.navProgress));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.progressTitle), findsWidgets);

      await tester.tap(find.text(AppStrings.navProfile));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.profileTitle), findsWidgets);

      // Return Home
      await tester.tap(find.text(AppStrings.navHome));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.sectionTodayWorkout), findsOneWidget);
    },
  );
}

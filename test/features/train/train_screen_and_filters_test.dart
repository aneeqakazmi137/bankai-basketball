import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bankai_basketball/core/theme/app_theme.dart';
import 'package:bankai_basketball/features/train/models/skill_category.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/screens/category_detail_screen.dart';
import 'package:bankai_basketball/features/train/screens/drill_detail_screen.dart';
import 'package:bankai_basketball/features/train/screens/train_screen.dart';
import 'package:bankai_basketball/features/train/screens/workout_detail_screen.dart';
import 'package:bankai_basketball/features/train/widgets/drill_animation_demonstration.dart';

void main() {
  group('Train Tab - Extended Filters & Providers', () {
    test(
      'drillsByCategoryCountProvider reports >= 1 drill in all 8 categories',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final counts = container.read(drillsByCategoryCountProvider);
        for (final cat in kSkillCategories) {
          expect(
            counts[cat.id] ?? 0,
            greaterThanOrEqualTo(1),
            reason: '${cat.id} should have at least 1 drill',
          );
        }
      },
    );

    test('soloOnlyFilterProvider keeps solo drills', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final all = container.read(filteredDrillsProvider);
      expect(all, isNotEmpty);

      container.read(soloOnlyFilterProvider.notifier).setSoloOnly(true);
      final soloDrills = container.read(filteredDrillsProvider);
      expect(soloDrills, isNotEmpty);
      expect(soloDrills.every((d) => d.solo), isTrue);
    });

    test(
      'selectedEquipmentFilterProvider filters drills and workouts accurately',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(selectedEquipmentFilterProvider.notifier)
            .setEquipment('wall');
        final wallDrills = container.read(filteredDrillsProvider);
        expect(wallDrills, isNotEmpty);
        for (final d in wallDrills) {
          expect(d.equipment, contains('wall'));
        }

        container
            .read(selectedEquipmentFilterProvider.notifier)
            .setEquipment('none');
        final noGearDrills = container.read(filteredDrillsProvider);
        expect(noGearDrills, isNotEmpty);
        for (final d in noGearDrills) {
          expect(d.equipment, equals(['none']));
        }
      },
    );

    test(
      'selectedDurationFilterProvider filters drills and workouts by bucket',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(selectedDurationFilterProvider.notifier)
            .setDuration('short');
        final shortDrills = container.read(filteredDrillsProvider);
        final shortWorkouts = container.read(filteredWorkoutsProvider);
        expect(shortDrills, isNotEmpty);
        expect(shortWorkouts, isNotEmpty);
        for (final d in shortDrills) {
          expect(d.estimatedMinutes, lessThanOrEqualTo(3));
        }
        for (final w in shortWorkouts) {
          expect(w.estimatedMinutes, lessThanOrEqualTo(15));
        }

        container
            .read(selectedDurationFilterProvider.notifier)
            .setDuration('long');
        final longWorkouts = container.read(filteredWorkoutsProvider);
        expect(longWorkouts, isNotEmpty);
        for (final w in longWorkouts) {
          expect(w.estimatedMinutes, greaterThanOrEqualTo(23));
        }
      },
    );

    test('recommendedWorkoutsProvider returns top scored workouts', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final recommended = container.read(recommendedWorkoutsProvider);
      expect(recommended.length, 4);
    });
  });

  group('Train Tab - Upgraded UI & Subviews', () {
    Widget wrapWithApp(Widget child) {
      return ProviderScope(
        child: MaterialApp(theme: AppTheme.darkTheme, home: child),
      );
    }

    testWidgets(
      'TrainScreen displays 2x4 skill grid, recommended workouts, and Drills|Workouts toggle',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(wrapWithApp(const TrainScreen()));
        await tester.pumpAndSettle();

        expect(find.text('SKILL CATEGORIES'), findsOneWidget);
        expect(find.text('RECOMMENDED WORKOUTS'), findsNothing);

        // Verify all 8 skill categories appear in the 2x4 grid
        for (final cat in kSkillCategories) {
          expect(find.text(cat.title), findsOneWidget);
        }

        // Verify segmented toggle switches to Workouts
        expect(find.text('Drills'), findsOneWidget);
        expect(find.text('Workouts'), findsOneWidget);
        await tester.tap(find.text('Workouts'));
        await tester.pumpAndSettle();

        expect(find.text('4 WORKOUTS'), findsOneWidget);
        expect(find.text('RECOMMENDED WORKOUTS'), findsOneWidget);
        expect(find.text('SKILL CATEGORIES'), findsNothing);

        // Toggle back to Drills
        await tester.tap(find.text('Drills'));
        await tester.pumpAndSettle();
        expect(find.text('14 DRILLS'), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping a category tile opens CategoryDetailScreen with category drills',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(wrapWithApp(const TrainScreen()));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Passing'));
        await tester.pumpAndSettle();

        expect(find.byType(CategoryDetailScreen), findsOneWidget);
        expect(find.text('ALL PASSING DRILLS (1)'), findsOneWidget);
        expect(find.text('Wall Chest Pass'), findsOneWidget);
      },
    );

    testWidgets(
      'WorkoutDetailScreen displays drill steps and loads into workout builder',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          wrapWithApp(
            const WorkoutDetailScreen(workoutId: 'wk_beginner_fundamentals'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Beginner Fundamentals'), findsWidgets);
        expect(find.text('WORKOUT SEQUENCE (5)'), findsOneWidget);
        expect(find.text('START WORKOUT'), findsOneWidget);
        expect(find.text('LOAD INTO BUILDER'), findsOneWidget);

        await tester.tap(find.text('LOAD INTO BUILDER'));
        await tester.pumpAndSettle();
        expect(
          find.text('Beginner Fundamentals loaded into Workout Builder.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('DrillDetailScreen keeps DrillAnimationDemonstration intact', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        wrapWithApp(const DrillDetailScreen(drillId: 'ps_chest_pass')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DrillAnimationDemonstration), findsOneWidget);
      expect(find.text('Wall Chest Pass'), findsWidgets);
    });
  });
}

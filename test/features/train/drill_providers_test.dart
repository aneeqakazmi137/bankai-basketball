import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

void main() {
  group('Train Tab - Drill Filtering and Search Providers', () {
    test(
      'filteredDrillsProvider returns all drills when query and category are null',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final drills = container.read(filteredDrillsProvider);
        expect(drills.isNotEmpty, isTrue);
        expect(drills.length, greaterThanOrEqualTo(10));
      },
    );

    test('filteredDrillsProvider filters accurately by category', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Filter by shooting
      container
          .read(selectedCategoryFilterProvider.notifier)
          .setCategory('shooting');
      final shootingDrills = container.read(filteredDrillsProvider);

      expect(shootingDrills.isNotEmpty, isTrue);
      for (final drill in shootingDrills) {
        expect(drill.category.toLowerCase(), 'shooting');
      }

      // Filter by ball_handling
      container
          .read(selectedCategoryFilterProvider.notifier)
          .setCategory('ball_handling');
      final handleDrills = container.read(filteredDrillsProvider);

      expect(handleDrills.isNotEmpty, isTrue);
      for (final drill in handleDrills) {
        expect(drill.category.toLowerCase(), 'ball_handling');
      }
    });

    test('filteredDrillsProvider filters accurately by difficulty', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(selectedDifficultyFilterProvider.notifier)
          .setDifficulty('beginner');
      final beginnerDrills = container.read(filteredDrillsProvider);

      expect(beginnerDrills.isNotEmpty, isTrue);
      for (final drill in beginnerDrills) {
        expect(drill.difficulty.toLowerCase(), 'beginner');
      }
    });

    test('filteredDrillsProvider searches by title, description, or tags', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Search for "Mikan"
      container.read(drillSearchQueryProvider.notifier).setQuery('mikan');
      final mikanResults = container.read(filteredDrillsProvider);

      expect(mikanResults.isNotEmpty, isTrue);
      expect(mikanResults.any((d) => d.id == 'fn_mikan_drill'), isTrue);

      // Search for "two-ball"
      container.read(drillSearchQueryProvider.notifier).setQuery('two-ball');
      final twoBallResults = container.read(filteredDrillsProvider);

      expect(twoBallResults.isNotEmpty, isTrue);
      expect(twoBallResults.first.id, 'bh_two_ball_pound');
    });

    test(
      'filteredDrillsProvider returns empty list when search yields no match',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(drillSearchQueryProvider.notifier)
            .setQuery('nonexistent_query_xyz');
        final results = container.read(filteredDrillsProvider);

        expect(results.isEmpty, isTrue);
      },
    );
  });

  group('WorkoutBuilderNotifier', () {
    const testDrill1 = Drill(
      id: 'test_drill_1',
      name: 'Pound Dribble',
      category: 'ball_handling',
      description: 'Test drill 1',
      difficulty: 'beginner',
      type: 'timed',
      durationSeconds: 30,
      sets: 3,
      restSeconds: 30,
    );

    const testDrill2 = Drill(
      id: 'test_drill_2',
      name: 'Spot Up Shoot',
      category: 'shooting',
      description: 'Test drill 2',
      difficulty: 'intermediate',
      type: 'reps',
      reps: 10,
      sets: 4,
      restSeconds: 30,
    );

    test('addDrill adds items and calculates duration correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(workoutBuilderProvider.notifier);
      expect(container.read(workoutBuilderCountProvider), 0);

      notifier.addDrill(testDrill1);
      expect(container.read(workoutBuilderCountProvider), 1);
      expect(container.read(workoutBuilderDurationProvider), greaterThan(0));

      // Adding the same drill again is a no-op (no duplicates)
      notifier.addDrill(testDrill1);
      expect(container.read(workoutBuilderCountProvider), 1);

      // Add second drill
      notifier.addDrill(testDrill2);
      expect(container.read(workoutBuilderCountProvider), 2);
    });

    test('toggleDrill adds when absent and removes when present', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(workoutBuilderProvider.notifier);

      notifier.toggleDrill(testDrill1);
      expect(notifier.containsDrill(testDrill1.id), isTrue);

      notifier.toggleDrill(testDrill1);
      expect(notifier.containsDrill(testDrill1.id), isFalse);
    });

    test('reorder drills changes order', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(workoutBuilderProvider.notifier);
      notifier.addDrill(testDrill1);
      notifier.addDrill(testDrill2);

      expect(container.read(workoutBuilderProvider)[0].drill.id, testDrill1.id);
      expect(container.read(workoutBuilderProvider)[1].drill.id, testDrill2.id);

      notifier.reorder(0, 2);

      expect(container.read(workoutBuilderProvider)[0].drill.id, testDrill2.id);
      expect(container.read(workoutBuilderProvider)[1].drill.id, testDrill1.id);
    });

    test('updateSets updates sets for item', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(workoutBuilderProvider.notifier);
      notifier.addDrill(testDrill1);

      notifier.updateSets(0, 5);
      expect(container.read(workoutBuilderProvider)[0].sets, 5);
    });

    test('clear resets builder to empty', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(workoutBuilderProvider.notifier);
      notifier.addDrill(testDrill1);
      notifier.addDrill(testDrill2);
      expect(container.read(workoutBuilderCountProvider), 2);

      notifier.clear();
      expect(container.read(workoutBuilderCountProvider), 0);
      expect(container.read(workoutBuilderDurationProvider), 0);
    });
  });
}

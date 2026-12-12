import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:bankai_basketball/data/repositories/drill_repository.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/features/train/providers/workout_catalog_fallback.dart';

void main() {
  const expectedCategories = [
    'ball_handling',
    'shooting',
    'finishing',
    'passing',
    'footwork',
    'defense',
    'athleticism',
    'conditioning',
  ];

  group('Content JSON Catalog Validation', () {
    test('drills.json has >= 40 valid drills and >= 5 per category', () {
      final raw = File('assets/content/drills.json').readAsStringSync();
      final decoded = jsonDecode(raw) as List<dynamic>;
      final drills = decoded
          .map((e) => Drill.fromJson(e as Map<String, dynamic>))
          .toList();

      expect(drills.length, greaterThanOrEqualTo(40));

      final ids = drills.map((d) => d.id).toSet();
      expect(ids.length, drills.length, reason: 'Drill IDs must be unique');

      final counts = <String, int>{
        for (final cat in expectedCategories) cat: 0,
      };
      for (final drill in drills) {
        expect(expectedCategories, contains(drill.category));
        expect([
          'beginner',
          'intermediate',
          'advanced',
        ], contains(drill.difficulty));
        expect(['timed', 'reps'], contains(drill.type));
        expect(['none', 'reps', 'makes'], contains(drill.tracking));
        expect(drill.sets, greaterThanOrEqualTo(1));
        expect(drill.instructions, isNotEmpty);
        expect(drill.coachingTips, isNotEmpty);
        expect(drill.goals, isNotEmpty);
        expect(drill.tags, isNotEmpty);
        counts[drill.category] = (counts[drill.category] ?? 0) + 1;
      }

      for (final cat in expectedCategories) {
        expect(
          counts[cat],
          greaterThanOrEqualTo(5),
          reason: 'Category $cat must have at least 5 drills',
        );
      }

      // Sync check with defaultDrillCatalog
      expect(defaultDrillCatalog.length, drills.length);
      expect(defaultDrillCatalog.map((d) => d.id).toSet(), ids);
    });

    test(
      'workouts.json has >= 12 valid workouts covering all 8 categories, 2 mixed full sessions, and 1 short warmup',
      () {
        final drillsRaw = File('assets/content/drills.json').readAsStringSync();
        final drills = (jsonDecode(drillsRaw) as List<dynamic>)
            .map((e) => Drill.fromJson(e as Map<String, dynamic>))
            .toList();
        final drillsById = {for (final d in drills) d.id: d};

        final workoutsRaw = File(
          'assets/content/workouts.json',
        ).readAsStringSync();
        final decoded = jsonDecode(workoutsRaw) as List<dynamic>;
        final workouts = decoded
            .map((e) => WorkoutTemplate.fromJson(e as Map<String, dynamic>))
            .toList();

        expect(workouts.length, greaterThanOrEqualTo(12));

        final ids = workouts.map((w) => w.id).toSet();
        expect(
          ids.length,
          workouts.length,
          reason: 'Workout IDs must be unique',
        );

        final coveredCategories = <String>{};
        var mixedFullCount = 0;
        var warmupCount = 0;

        for (final template in workouts) {
          expect(template.name, isNotEmpty);
          expect(template.description, isNotEmpty);
          expect([
            'beginner',
            'intermediate',
            'advanced',
          ], contains(template.difficulty));
          expect(template.items, isNotEmpty);
          coveredCategories.add(template.primaryCategory);

          if (template.primaryCategory == 'mixed' &&
              template.tags.contains('full_session')) {
            mixedFullCount++;
          }
          if (template.tags.contains('warmup') &&
              template.estimatedMinutes <= 12) {
            warmupCount++;
          }

          for (final item in template.items) {
            expect(
              drillsById.containsKey(item.drillId),
              isTrue,
              reason: 'Missing drillId ${item.drillId} in ${template.id}',
            );
          }

          final hydrated = template.toWorkout(drillsById);
          expect(hydrated.items.length, template.items.length);
        }

        for (final cat in expectedCategories) {
          expect(
            coveredCategories,
            contains(cat),
            reason: 'Workouts must cover category $cat',
          );
        }
        expect(mixedFullCount, greaterThanOrEqualTo(2));
        expect(warmupCount, greaterThanOrEqualTo(1));

        // Sync check with fallback catalog
        expect(defaultWorkoutCatalog.length, workouts.length);
        expect(defaultWorkoutCatalog.map((w) => w.id).toSet(), ids);
      },
    );

    test('challenge_templates.json has 8 valid challenge templates', () {
      final raw = File(
        'assets/content/challenge_templates.json',
      ).readAsStringSync();
      final list = jsonDecode(raw) as List<dynamic>;
      expect(list.length, 8);

      final ids = <String>{};
      for (final rawItem in list) {
        final item = rawItem as Map<String, dynamic>;
        final id = item['id'] as String;
        expect(ids.add(id), isTrue);
        expect(item['title'], isA<String>());
        expect((item['title'] as String).isNotEmpty, isTrue);
        expect(item['description'], isA<String>());
        expect(['daily', 'weekly'], contains(item['period']));
        expect(item['metric'], isA<String>());
        expect(item['target'] as int, greaterThan(0));
        expect(item['rewardXp'] as int, greaterThan(0));
      }
    });

    test('achievements.json has 17 valid achievement definitions', () {
      final raw = File('assets/content/achievements.json').readAsStringSync();
      final list = jsonDecode(raw) as List<dynamic>;
      expect(list.length, 17);

      final ids = <String>{};
      for (final rawItem in list) {
        final item = rawItem as Map<String, dynamic>;
        final id = item['id'] as String;
        expect(ids.add(id), isTrue);
        expect((item['title'] as String).isNotEmpty, isTrue);
        expect((item['description'] as String).isNotEmpty, isTrue);
        expect((item['category'] as String).isNotEmpty, isTrue);
        expect((item['icon'] as String).isNotEmpty, isTrue);
        expect((item['metric'] as String).isNotEmpty, isTrue);
        expect(item['target'] as int, greaterThan(0));
      }
    });
  });
}

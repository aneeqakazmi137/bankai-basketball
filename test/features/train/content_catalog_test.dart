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
    test(
      'drills.json is a small curated set covering every skill category',
      () {
        final raw = File('assets/content/drills.json').readAsStringSync();
        final decoded = jsonDecode(raw) as List<dynamic>;
        final drills = decoded
            .map((e) => Drill.fromJson(e as Map<String, dynamic>))
            .toList();

        expect(drills.length, greaterThanOrEqualTo(10));
        expect(drills.length, lessThanOrEqualTo(20));

        final ids = drills.map((d) => d.id).toSet();
        expect(ids.length, drills.length, reason: 'Drill IDs must be unique');

        final names = drills.map((d) => d.name.toLowerCase()).toSet();
        expect(
          names.length,
          drills.length,
          reason: 'Drill names must be unique',
        );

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
          expect(drill.description.endsWith('.'), isTrue);
          expect(drill.instructions.length, lessThanOrEqualTo(3));
          counts[drill.category] = (counts[drill.category] ?? 0) + 1;
        }

        for (final cat in expectedCategories) {
          expect(
            counts[cat],
            greaterThanOrEqualTo(1),
            reason: 'Category $cat must have at least 1 drill',
          );
        }

        // Sync check with defaultDrillCatalog
        expect(defaultDrillCatalog.length, drills.length);
        expect(defaultDrillCatalog.map((d) => d.id).toSet(), ids);
      },
    );

    test('drills.json has a beginner, intermediate and advanced tier', () {
      final raw = File('assets/content/drills.json').readAsStringSync();
      final drills = (jsonDecode(raw) as List<dynamic>)
          .map((e) => Drill.fromJson(e as Map<String, dynamic>))
          .toList();

      for (final level in ['beginner', 'intermediate', 'advanced']) {
        expect(
          drills.where((d) => d.difficulty == level).length,
          greaterThanOrEqualTo(3),
          reason: 'The $level tier needs at least 3 drills',
        );
      }
    });

    test('workouts.json has 4 short workouts with valid drill references', () {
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

      expect(workouts, hasLength(4));

      final ids = workouts.map((w) => w.id).toSet();
      expect(ids.length, workouts.length, reason: 'Workout IDs must be unique');

      final names = workouts.map((w) => w.name).toSet();
      expect(names, {
        'Quick Warmup',
        'Beginner Fundamentals',
        'Scoring & Handles',
        'Game Conditioning',
      });

      for (final template in workouts) {
        expect(template.description, isNotEmpty);
        expect(template.description.endsWith('.'), isTrue);
        expect([
          'beginner',
          'intermediate',
          'advanced',
        ], contains(template.difficulty));
        expect(template.items, isNotEmpty);
        expect(template.estimatedMinutes, lessThanOrEqualTo(25));
        expect(template.estimatedMinutes, greaterThan(0));

        for (final item in template.items) {
          expect(
            drillsById.containsKey(item.drillId),
            isTrue,
            reason: 'Missing drillId ${item.drillId} in ${template.id}',
          );
        }

        final hydrated = template.toWorkout(drillsById);
        expect(hydrated.items.length, template.items.length);
        expect(hydrated.totalDrills, greaterThanOrEqualTo(3));
      }

      // Sync check with fallback catalog
      expect(defaultWorkoutCatalog.length, workouts.length);
      expect(defaultWorkoutCatalog.map((w) => w.id).toSet(), ids);
    });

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

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';
import 'package:bankai_basketball/domain/rules/achievement_evaluator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const evaluator = AchievementEvaluator();

  AchievementStats buildStats({
    int qualifyingWorkoutsCount = 0,
    int currentStreak = 0,
    int bestStreak = 0,
    int totalActiveMinutes = 0,
    Map<String, int> categoryDrillCounts = const {},
    int currentLevel = 1,
    int completedChallengesCount = 0,
    int personalRecordsBrokenCount = 0,
  }) {
    return AchievementStats(
      qualifyingWorkoutsCount: qualifyingWorkoutsCount,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      totalActiveMinutes: totalActiveMinutes,
      categoryDrillCounts: categoryDrillCounts,
      currentLevel: currentLevel,
      completedChallengesCount: completedChallengesCount,
      personalRecordsBrokenCount: personalRecordsBrokenCount,
    );
  }

  group('AchievementEvaluator', () {
    test('defines all 17 PRD achievements', () {
      expect(AchievementEvaluator.allAchievementIds.length, 17);
      expect(AchievementEvaluator.allAchievementIds.toSet().length, 17);
    });

    test('unlocks nothing for empty zero stats', () {
      final unlocks = evaluator.evaluateNewUnlocks(
        stats: buildStats(),
        unlockedIds: {},
      );
      expect(unlocks, isEmpty);
    });

    test('evaluates workout count boundaries (1, 5, 25, 100)', () {
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementFirstWorkout,
          stats: buildStats(qualifyingWorkoutsCount: 0),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementFirstWorkout,
          stats: buildStats(qualifyingWorkoutsCount: 1),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementWorkouts5,
          stats: buildStats(qualifyingWorkoutsCount: 4),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementWorkouts5,
          stats: buildStats(qualifyingWorkoutsCount: 5),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementWorkouts25,
          stats: buildStats(qualifyingWorkoutsCount: 24),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementWorkouts25,
          stats: buildStats(qualifyingWorkoutsCount: 25),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementWorkouts100,
          stats: buildStats(qualifyingWorkoutsCount: 99),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementWorkouts100,
          stats: buildStats(qualifyingWorkoutsCount: 100),
        ),
        isTrue,
      );
    });

    test('evaluates streak boundaries (3, 7, 14, 30)', () {
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementStreak3,
          stats: buildStats(currentStreak: 2, bestStreak: 2),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementStreak3,
          stats: buildStats(currentStreak: 3),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementStreak7,
          stats: buildStats(currentStreak: 1, bestStreak: 7),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementStreak14,
          stats: buildStats(bestStreak: 13),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementStreak14,
          stats: buildStats(bestStreak: 14),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementStreak30,
          stats: buildStats(bestStreak: 29),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementStreak30,
          stats: buildStats(bestStreak: 30),
        ),
        isTrue,
      );
    });

    test('evaluates active time boundaries (60, 600)', () {
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementTime60,
          stats: buildStats(totalActiveMinutes: 59),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementTime60,
          stats: buildStats(totalActiveMinutes: 60),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementTime600,
          stats: buildStats(totalActiveMinutes: 599),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementTime600,
          stats: buildStats(totalActiveMinutes: 600),
        ),
        isTrue,
      );
    });

    test('evaluates explorer and specialist category achievements', () {
      final sevenCategories = {
        for (final cat in GamificationConstants.allCategories.take(7)) cat: 1,
      };
      final allEight = {
        for (final cat in GamificationConstants.allCategories) cat: 1,
      };

      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementExplorer,
          stats: buildStats(categoryDrillCounts: sevenCategories),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementExplorer,
          stats: buildStats(categoryDrillCounts: allEight),
        ),
        isTrue,
      );

      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementSpecialist,
          stats: buildStats(categoryDrillCounts: {'shooting': 24}),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementSpecialist,
          stats: buildStats(categoryDrillCounts: {'shooting': 25}),
        ),
        isTrue,
      );
    });

    test('evaluates level, challenge, and personal record achievements', () {
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementLevel5,
          stats: buildStats(currentLevel: 4),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementLevel5,
          stats: buildStats(currentLevel: 5),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementLevel10,
          stats: buildStats(currentLevel: 9),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementLevel10,
          stats: buildStats(currentLevel: 10),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementChallenge1,
          stats: buildStats(completedChallengesCount: 0),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementChallenge1,
          stats: buildStats(completedChallengesCount: 1),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementChallenge10,
          stats: buildStats(completedChallengesCount: 9),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementChallenge10,
          stats: buildStats(completedChallengesCount: 10),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementRecord1,
          stats: buildStats(personalRecordsBrokenCount: 0),
        ),
        isFalse,
      );
      expect(
        evaluator.isConditionMet(
          id: GamificationConstants.achievementRecord1,
          stats: buildStats(personalRecordsBrokenCount: 1),
        ),
        isTrue,
      );
      expect(
        evaluator.isConditionMet(
          id: 'unknown_id',
          stats: buildStats(qualifyingWorkoutsCount: 999),
        ),
        isFalse,
      );
    });

    test('never returns already unlocked achievements', () {
      final stats = buildStats(
        qualifyingWorkoutsCount: 5,
        currentStreak: 3,
        currentLevel: 5,
      );

      final firstPass = evaluator.evaluateNewUnlocks(
        stats: stats,
        unlockedIds: {},
      );
      expect(
        firstPass,
        containsAll([
          GamificationConstants.achievementFirstWorkout,
          GamificationConstants.achievementWorkouts5,
          GamificationConstants.achievementStreak3,
          GamificationConstants.achievementLevel5,
        ]),
      );

      final secondPass = evaluator.evaluateNewUnlocks(
        stats: stats,
        unlockedIds: firstPass.toSet(),
      );
      expect(secondPass, isEmpty);
    });
  });
}

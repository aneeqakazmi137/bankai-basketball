import 'dart:math' as math;

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';

/// Pure Dart evaluator for all 17 MVP achievements.
///
/// Follows PRD section 15.6.
class AchievementEvaluator {
  const AchievementEvaluator();

  static const List<String> allAchievementIds = [
    GamificationConstants.achievementFirstWorkout,
    GamificationConstants.achievementWorkouts5,
    GamificationConstants.achievementWorkouts25,
    GamificationConstants.achievementWorkouts100,
    GamificationConstants.achievementStreak3,
    GamificationConstants.achievementStreak7,
    GamificationConstants.achievementStreak14,
    GamificationConstants.achievementStreak30,
    GamificationConstants.achievementTime60,
    GamificationConstants.achievementTime600,
    GamificationConstants.achievementExplorer,
    GamificationConstants.achievementSpecialist,
    GamificationConstants.achievementLevel5,
    GamificationConstants.achievementLevel10,
    GamificationConstants.achievementChallenge1,
    GamificationConstants.achievementChallenge10,
    GamificationConstants.achievementRecord1,
  ];

  /// Returns achievement IDs whose condition is satisfied by [stats]
  /// and that are not already present in [unlockedIds].
  List<String> evaluateNewUnlocks({
    required AchievementStats stats,
    required Set<String> unlockedIds,
  }) {
    final newlyUnlocked = <String>[];
    for (final id in allAchievementIds) {
      if (unlockedIds.contains(id)) continue;
      if (isConditionMet(id: id, stats: stats)) {
        newlyUnlocked.add(id);
      }
    }
    return newlyUnlocked;
  }

  /// Checks whether the condition for [id] is satisfied by [stats].
  bool isConditionMet({required String id, required AchievementStats stats}) {
    final peakStreak = math.max(stats.currentStreak, stats.bestStreak);

    switch (id) {
      case GamificationConstants.achievementFirstWorkout:
        return stats.qualifyingWorkoutsCount >= 1;
      case GamificationConstants.achievementWorkouts5:
        return stats.qualifyingWorkoutsCount >= 5;
      case GamificationConstants.achievementWorkouts25:
        return stats.qualifyingWorkoutsCount >= 25;
      case GamificationConstants.achievementWorkouts100:
        return stats.qualifyingWorkoutsCount >= 100;
      case GamificationConstants.achievementStreak3:
        return peakStreak >= 3;
      case GamificationConstants.achievementStreak7:
        return peakStreak >= 7;
      case GamificationConstants.achievementStreak14:
        return peakStreak >= 14;
      case GamificationConstants.achievementStreak30:
        return peakStreak >= 30;
      case GamificationConstants.achievementTime60:
        return stats.totalActiveMinutes >= 60;
      case GamificationConstants.achievementTime600:
        return stats.totalActiveMinutes >= 600;
      case GamificationConstants.achievementExplorer:
        return stats.allCategories.isNotEmpty &&
            stats.allCategories.every(
              (category) => (stats.categoryDrillCounts[category] ?? 0) >= 1,
            );
      case GamificationConstants.achievementSpecialist:
        return stats.categoryDrillCounts.values.any(
          (count) =>
              count >= GamificationConstants.specialistCategoryDrillTarget,
        );
      case GamificationConstants.achievementLevel5:
        return stats.currentLevel >= 5;
      case GamificationConstants.achievementLevel10:
        return stats.currentLevel >= 10;
      case GamificationConstants.achievementChallenge1:
        return stats.completedChallengesCount >= 1;
      case GamificationConstants.achievementChallenge10:
        return stats.completedChallengesCount >= 10;
      case GamificationConstants.achievementRecord1:
        return stats.personalRecordsBrokenCount >= 1;
      default:
        return false;
    }
  }
}

/// Centralized constants for all gamification, XP, level, streak,
/// challenge, and analytics rules.
///
/// Follows PRD sections 15, 16, and 17, and AGENTS.md section 5 rule 9.
abstract final class GamificationConstants {
  // XP Per Workout (PRD 15.2)
  static const int xpPerCompletedDrill = 10;
  static const int xpCompletionBonus = 20;
  static const int secondsPerTimeBonusPoint = 120;
  static const int maxTimeBonusXp = 15;
  static const int streakBonusMultiplier = 2;
  static const int maxStreakBonusDays = 7;
  static const int dailyWorkoutXpCap = 250;

  // Levels & Ranks (PRD 15.3 - 15.4)
  static const int levelFormulaMultiplier = 25;
  static const int rankSealedMaxLevel = 4;
  static const int rankAwakenedMaxLevel = 9;
  static const int rankReleasedMaxLevel = 19;
  static const int rankAscendedMaxLevel = 29;

  static const String rankSealed = 'Sealed';
  static const String rankAwakened = 'Awakened';
  static const String rankReleased = 'Released';
  static const String rankAscended = 'Ascended';
  static const String rankBankai = 'Bankai';

  // Streak & Weekly Goal (PRD 15.5)
  static const int restDayTolerance = 1;
  static const int defaultWeeklyGoalSessions = 3;

  // Challenges (PRD 16.2 - 16.3)
  static const int weeklyCategoryLookbackDays = 14;
  static const String periodDaily = 'daily';
  static const String periodWeekly = 'weekly';

  static const String metricWorkouts = 'workouts';
  static const String metricActiveMinutes = 'activeMinutes';
  static const String metricDrills = 'drills';
  static const String metricCategoryDrills = 'categoryDrills';
  static const String metricDistinctDays = 'distinctDays';
  static const String metricWorkoutXp = 'workoutXp';

  // Canonical Skill Categories (PRD 13.1 & 16.3)
  static const List<String> allCategories = [
    'ball_handling',
    'shooting',
    'finishing',
    'passing',
    'footwork',
    'defense',
    'athleticism',
    'conditioning',
  ];

  // Analytics Personal Records (PRD 17.1)
  static const int minShootingAttemptsForRecord = 10;

  // Achievement IDs (PRD 15.6)
  static const String achievementFirstWorkout = 'first_workout';
  static const String achievementWorkouts5 = 'workouts_5';
  static const String achievementWorkouts25 = 'workouts_25';
  static const String achievementWorkouts100 = 'workouts_100';
  static const String achievementStreak3 = 'streak_3';
  static const String achievementStreak7 = 'streak_7';
  static const String achievementStreak14 = 'streak_14';
  static const String achievementStreak30 = 'streak_30';
  static const String achievementTime60 = 'time_60';
  static const String achievementTime600 = 'time_600';
  static const String achievementExplorer = 'explorer';
  static const String achievementSpecialist = 'specialist';
  static const String achievementLevel5 = 'level_5';
  static const String achievementLevel10 = 'level_10';
  static const String achievementChallenge1 = 'challenge_1';
  static const String achievementChallenge10 = 'challenge_10';
  static const String achievementRecord1 = 'record_1';

  static const int specialistCategoryDrillTarget = 25;
}

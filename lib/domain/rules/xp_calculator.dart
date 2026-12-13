import 'dart:math' as math;

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';

/// Pure Dart calculator for workout session XP awards and daily cap enforcement.
///
/// Follows PRD section 15.2.
class XpCalculator {
  const XpCalculator();

  XpBreakdown calculate({
    required int completedDrillsCount,
    required bool isPartial,
    required int activeSeconds,
    required int currentStreak,
    required bool isFirstQualifyingSessionToday,
    required int workoutXpEarnedToday,
  }) {
    final safeCompleted = math.max<int>(0, completedDrillsCount);
    final safeSeconds = math.max<int>(0, activeSeconds);
    final safeStreak = math.max<int>(0, currentStreak);
    final safeEarnedToday = math.max<int>(0, workoutXpEarnedToday);

    final drillXp = safeCompleted * GamificationConstants.xpPerCompletedDrill;

    final qualifiesForCompletion = !isPartial && safeCompleted > 0;
    final completionBonus = qualifiesForCompletion
        ? GamificationConstants.xpCompletionBonus
        : 0;

    final rawTimePoints =
        safeSeconds ~/ GamificationConstants.secondsPerTimeBonusPoint;
    final timeBonus = math.min<int>(
      rawTimePoints,
      GamificationConstants.maxTimeBonusXp,
    );

    final isQualifying = safeCompleted > 0;
    final streakBonus = (isFirstQualifyingSessionToday && isQualifying)
        ? GamificationConstants.streakBonusMultiplier *
              math.min<int>(
                safeStreak,
                GamificationConstants.maxStreakBonusDays,
              )
        : 0;

    final rawTotal = drillXp + completionBonus + timeBonus + streakBonus;
    final remainingCap = math.max<int>(
      0,
      GamificationConstants.dailyWorkoutXpCap - safeEarnedToday,
    );
    final awardedTotal = math.min<int>(rawTotal, remainingCap);

    return XpBreakdown(
      drillXp: drillXp,
      completionBonus: completionBonus,
      timeBonus: timeBonus,
      streakBonus: streakBonus,
      rawTotal: rawTotal,
      awardedTotal: awardedTotal,
      wasCapped: awardedTotal < rawTotal,
      remainingDailyCapAfter: remainingCap - awardedTotal,
    );
  }
}

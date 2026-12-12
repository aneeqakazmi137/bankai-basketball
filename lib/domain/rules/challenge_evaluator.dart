import 'dart:math' as math;

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';

/// Pure Dart evaluator that derives challenge progress and completion status
/// from saved workout sessions inside each challenge's local date range.
///
/// Follows PRD sections 16.1, 16.2, and 16.4.
class ChallengeEvaluator {
  const ChallengeEvaluator();

  /// Evaluates all [challenges] against [sessions].
  List<ChallengeProgressResult> evaluateAll({
    required List<ChallengeInstanceSpec> challenges,
    required List<SessionAnalyticsRecord> sessions,
  }) {
    return challenges
        .map(
          (challenge) =>
              evaluate(challenge: challenge, sessions: sessions),
        )
        .toList();
  }

  /// Derives progress for a single [challenge] from [sessions] in its range.
  ChallengeProgressResult evaluate({
    required ChallengeInstanceSpec challenge,
    required List<SessionAnalyticsRecord> sessions,
  }) {
    final sessionsInRange = sessions.where((s) => _isInRange(s, challenge));
    final progress = _calculateMetricProgress(
      challenge: challenge,
      sessionsInRange: sessionsInRange,
    );

    final reachedTarget = challenge.target > 0 && progress >= challenge.target;
    final isCompleted = challenge.isCompleted || reachedTarget;
    final newlyCompleted = !challenge.isCompleted && reachedTarget;

    final fraction = challenge.target > 0
        ? (progress / challenge.target).clamp(0.0, 1.0)
        : 1.0;

    return ChallengeProgressResult(
      challengeId: challenge.id,
      currentProgress: math.min(progress, challenge.target),
      target: challenge.target,
      isCompleted: isCompleted,
      newlyCompleted: newlyCompleted,
      progressFraction: isCompleted ? 1.0 : fraction,
    );
  }

  /// Returns whether an incomplete [challenge] is past its [endDate] relative
  /// to [todayLocalDate] (`YYYY-MM-DD`).
  bool isExpired({
    required ChallengeInstanceSpec challenge,
    required String todayLocalDate,
  }) {
    return !challenge.isCompleted &&
        challenge.endDate.compareTo(todayLocalDate) < 0;
  }

  bool _isInRange(
    SessionAnalyticsRecord session,
    ChallengeInstanceSpec challenge,
  ) {
    return session.localDate.compareTo(challenge.startDate) >= 0 &&
        session.localDate.compareTo(challenge.endDate) <= 0;
  }

  int _calculateMetricProgress({
    required ChallengeInstanceSpec challenge,
    required Iterable<SessionAnalyticsRecord> sessionsInRange,
  }) {
    switch (challenge.metric) {
      case GamificationConstants.metricWorkouts:
        return sessionsInRange.where((s) => s.isQualifying).length;
      case GamificationConstants.metricActiveMinutes:
        final totalSeconds = sessionsInRange
            .where((s) => s.status != 'abandoned')
            .fold<int>(0, (sum, s) => sum + math.max(0, s.activeSeconds));
        return totalSeconds ~/ 60;
      case GamificationConstants.metricDrills:
        return sessionsInRange
            .expand((s) => s.drillResults)
            .where((d) => d.isCompleted)
            .length;
      case GamificationConstants.metricCategoryDrills:
        final targetCategory = challenge.category;
        if (targetCategory == null) return 0;
        return sessionsInRange
            .expand((s) => s.drillResults)
            .where((d) => d.isCompleted && d.category == targetCategory)
            .length;
      case GamificationConstants.metricDistinctDays:
        return sessionsInRange
            .where((s) => s.isQualifying)
            .map((s) => s.localDate)
            .toSet()
            .length;
      case GamificationConstants.metricWorkoutXp:
        return sessionsInRange.fold<int>(
          0,
          (sum, s) => sum + math.max(0, s.xpEarned),
        );
      default:
        return 0;
    }
  }
}

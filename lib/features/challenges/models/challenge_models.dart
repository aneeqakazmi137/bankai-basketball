/// Domain view-models for the Challenges feature.
///
/// Follows PRD section 11.8 and 16.
enum ChallengePeriod { daily, weekly }

enum ChallengeStatus { active, completed, expired }

class ChallengeItem {
  const ChallengeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.period,
    required this.status,
    required this.currentProgress,
    required this.targetValue,
    required this.unitLabel,
    required this.rewardXp,
    required this.periodLabel,
    this.category,
  });

  final String id;
  final String title;
  final String description;
  final ChallengePeriod period;
  final ChallengeStatus status;
  final int currentProgress;
  final int targetValue;
  final String unitLabel;
  final int rewardXp;
  final String periodLabel;
  final String? category;

  double get progressFraction =>
      targetValue <= 0 ? 0.0 : (currentProgress / targetValue).clamp(0.0, 1.0);

  int get remaining => (targetValue - currentProgress).clamp(0, targetValue);

  String get remainingLabel {
    if (status == ChallengeStatus.completed) {
      return 'Target reached';
    }
    if (status == ChallengeStatus.expired) {
      return '$currentProgress / $targetValue $unitLabel';
    }
    return '$remaining $unitLabel remaining';
  }
}

class ChallengesState {
  const ChallengesState({
    this.active = const [],
    this.completed = const [],
    this.expired = const [],
  });

  /// Active challenges (1 Daily + 2 Weekly per PRD 16.3).
  final List<ChallengeItem> active;
  final List<ChallengeItem> completed;
  final List<ChallengeItem> expired;

  bool get isEmpty => active.isEmpty && completed.isEmpty && expired.isEmpty;

  factory ChallengesState.defaultInitial() {
    return const ChallengesState(
      active: [
        ChallengeItem(
          id: 'daily_show_up',
          title: 'Show Up',
          description: 'Complete 1 workout session today.',
          period: ChallengePeriod.daily,
          status: ChallengeStatus.active,
          currentProgress: 0,
          targetValue: 1,
          unitLabel: 'workout',
          rewardXp: 30,
          periodLabel: 'Daily • Resets at midnight',
        ),
        ChallengeItem(
          id: 'weekly_volume_45',
          title: 'Court Time',
          description: 'Log 45 active training minutes this week.',
          period: ChallengePeriod.weekly,
          status: ChallengeStatus.active,
          currentProgress: 0,
          targetValue: 45,
          unitLabel: 'min',
          rewardXp: 75,
          periodLabel: 'Weekly • Resets Monday',
        ),
        ChallengeItem(
          id: 'weekly_focus_category',
          title: 'Skill Sharpening',
          description: 'Complete 3 Ball Handling drills this week.',
          period: ChallengePeriod.weekly,
          status: ChallengeStatus.active,
          currentProgress: 0,
          targetValue: 3,
          unitLabel: 'drills',
          rewardXp: 60,
          periodLabel: 'Weekly • Resets Monday',
          category: 'Ball Handling',
        ),
      ],
    );
  }
}

import 'package:bankai_basketball/domain/models/gamification_models.dart';
import 'package:bankai_basketball/domain/rules/analytics_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = AnalyticsCalculator();

  group('AnalyticsCalculator', () {
    test('returns clean empty summary when there are no sessions', () {
      final summary = calculator.calculate(
        sessions: [],
        range: AnalyticsRange.week,
        todayLocalDate: '2026-11-22',
      );

      expect(summary.totalWorkouts, 0);
      expect(summary.totalActiveSeconds, 0);
      expect(summary.totalActiveMinutes, 0);
      expect(summary.averageSessionSeconds, 0);
      expect(summary.drillsCompleted, 0);
      expect(summary.activeDays, 0);
      expect(summary.trainingFrequencyPerWeek, 0.0);
      expect(summary.currentStreak, 0);
      expect(summary.bestStreak, 0);
      expect(summary.dailyActiveSeconds, isEmpty);
      expect(summary.categoryDistribution, isEmpty);
      expect(summary.personalRecords, isEmpty);
    });

    test('filters week, month, and all ranges and aggregates metrics', () {
      const sessions = [
        // Inside 7-day week (2026-11-16..2026-11-22)
        SessionAnalyticsRecord(
          id: 's1',
          localDate: '2026-11-22',
          status: 'completed',
          activeSeconds: 1200,
          drillsCompleted: 2,
          xpEarned: 80,
          drillResults: [
            DrillAnalyticsRecord(
              drillId: 'd_reps',
              drillName: 'Form Shooting',
              category: 'shooting',
              status: 'completed',
              activeSeconds: 600,
              tracking: 'reps',
              actualRepsTotal: 50,
            ),
            DrillAnalyticsRecord(
              drillId: 'd_makes_low',
              drillName: 'Quick Free Throws',
              category: 'shooting',
              status: 'completed',
              activeSeconds: 600,
              tracking: 'makes',
              makes: 9,
              attempts: 9, // below min 10 attempts -> not eligible for PR
            ),
          ],
        ),
        // Inside month (2026-10-24..2026-11-22) but outside week
        SessionAnalyticsRecord(
          id: 's2',
          localDate: '2026-11-10',
          status: 'completed',
          activeSeconds: 1800,
          drillsCompleted: 1,
          xpEarned: 60,
          drillResults: [
            DrillAnalyticsRecord(
              drillId: 'd_makes_valid',
              drillName: 'Spot Up 3s',
              category: 'shooting',
              status: 'completed',
              activeSeconds: 900,
              tracking: 'makes',
              makes: 16,
              attempts: 20, // 80%
            ),
          ],
        ),
        // Outside month (older than 30 days)
        SessionAnalyticsRecord(
          id: 's3',
          localDate: '2026-10-01',
          status: 'completed',
          activeSeconds: 600,
          drillsCompleted: 1,
          xpEarned: 40,
          drillResults: [
            DrillAnalyticsRecord(
              drillId: 'd_handle',
              drillName: 'Pound Dribble',
              category: 'ball_handling',
              status: 'completed',
              activeSeconds: 600,
              tracking: 'reps',
              actualRepsTotal: 80,
            ),
          ],
        ),
      ];

      final week = calculator.calculate(
        sessions: sessions,
        range: AnalyticsRange.week,
        todayLocalDate: '2026-11-22',
      );
      expect(week.totalWorkouts, 1);
      expect(week.totalActiveSeconds, 1200);
      expect(week.totalActiveMinutes, 20);
      expect(week.averageSessionSeconds, 1200);
      expect(week.drillsCompleted, 2);
      expect(week.activeDays, 1);
      expect(week.categoryDistribution, {'shooting': 2});
      expect(week.totalXp, 80);

      final month = calculator.calculate(
        sessions: sessions,
        range: AnalyticsRange.month,
        todayLocalDate: '2026-11-22',
      );
      expect(month.totalWorkouts, 2);
      expect(month.totalActiveSeconds, 3000);
      expect(month.drillsCompleted, 3);
      expect(month.averageSessionSeconds, 1500);

      final all = calculator.calculate(
        sessions: sessions,
        range: AnalyticsRange.all,
        todayLocalDate: '2026-11-22',
        totalXpOverride: 500,
      );
      expect(all.totalWorkouts, 3);
      expect(all.totalActiveSeconds, 3600);
      expect(all.drillsCompleted, 4);
      expect(all.categoryDistribution, {'shooting': 3, 'ball_handling': 1});
      expect(all.totalXp, 500);

      // Personal records across all history
      final prByType = {
        for (final pr in all.personalRecords) pr.type: pr,
      };
      expect(prByType['best_reps']?.value, 80);
      expect(prByType['best_reps']?.drillId, 'd_handle');
      expect(prByType['best_shooting_pct']?.value, closeTo(80.0, 0.01));
      expect(prByType['best_shooting_pct']?.drillId, 'd_makes_valid');
      expect(prByType['longest_session']?.value, 1800);
      expect(prByType['best_streak']?.value, 1);
    });

    test('omits shooting PR when attempts are under minimum 10', () {
      const sessions = [
        SessionAnalyticsRecord(
          id: 's1',
          localDate: '2026-11-22',
          status: 'completed',
          activeSeconds: 300,
          drillsCompleted: 1,
          xpEarned: 32,
          drillResults: [
            DrillAnalyticsRecord(
              drillId: 'd1',
              drillName: 'Free Throws',
              category: 'shooting',
              status: 'completed',
              activeSeconds: 300,
              tracking: 'makes',
              makes: 9,
              attempts: 9,
            ),
          ],
        ),
      ];

      final summary = calculator.calculate(
        sessions: sessions,
        range: AnalyticsRange.all,
        todayLocalDate: '2026-11-22',
      );

      expect(
        summary.personalRecords.any((pr) => pr.type == 'best_shooting_pct'),
        isFalse,
      );
    });
  });
}

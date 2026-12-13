import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';
import 'package:bankai_basketball/domain/rules/challenge_evaluator.dart';
import 'package:bankai_basketball/domain/rules/challenge_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scheduler = ChallengeScheduler();
  const evaluator = ChallengeEvaluator();

  const templates = [
    ChallengeTemplateSpec(
      id: 'daily_show_up',
      period: GamificationConstants.periodDaily,
      name: 'Show Up',
      metric: GamificationConstants.metricWorkouts,
      target: 1,
      rewardXp: 30,
    ),
    ChallengeTemplateSpec(
      id: 'daily_fifteen_minutes',
      period: GamificationConstants.periodDaily,
      name: 'Fifteen Minutes',
      metric: GamificationConstants.metricActiveMinutes,
      target: 15,
      rewardXp: 30,
    ),
    ChallengeTemplateSpec(
      id: 'daily_drill_five',
      period: GamificationConstants.periodDaily,
      name: 'Drill Five',
      metric: GamificationConstants.metricDrills,
      target: 5,
      rewardXp: 30,
    ),
    ChallengeTemplateSpec(
      id: 'weekly_three_days',
      period: GamificationConstants.periodWeekly,
      name: 'Three Days',
      metric: GamificationConstants.metricDistinctDays,
      target: 3,
      rewardXp: 120,
    ),
    ChallengeTemplateSpec(
      id: 'weekly_hundred_minutes',
      period: GamificationConstants.periodWeekly,
      name: 'Hundred Minutes',
      metric: GamificationConstants.metricActiveMinutes,
      target: 100,
      rewardXp: 120,
    ),
    ChallengeTemplateSpec(
      id: 'weekly_twenty_drills',
      period: GamificationConstants.periodWeekly,
      name: 'Twenty Drills',
      metric: GamificationConstants.metricDrills,
      target: 20,
      rewardXp: 120,
    ),
    ChallengeTemplateSpec(
      id: 'weekly_category_focus',
      period: GamificationConstants.periodWeekly,
      name: 'Category Focus',
      metric: GamificationConstants.metricCategoryDrills,
      target: 8,
      rewardXp: 150,
    ),
    ChallengeTemplateSpec(
      id: 'weekly_four_hundred',
      period: GamificationConstants.periodWeekly,
      name: 'Four Hundred',
      metric: GamificationConstants.metricWorkoutXp,
      target: 400,
      rewardXp: 150,
    ),
  ];

  group('ChallengeScheduler', () {
    test('formats date keys, ISO week keys, and Monday-Sunday bounds', () {
      expect(scheduler.formatDateKey(DateTime(2026, 11, 22)), '2026-11-22');
      expect(scheduler.formatWeekKey(DateTime(2026, 11, 22)), '2026-W47');
      expect(scheduler.formatWeekKey(DateTime(2026, 1, 1)), '2026-W01');
      expect(scheduler.formatWeekKey(DateTime(2025, 12, 29)), '2026-W01');

      final bounds = scheduler.weekBounds(DateTime(2026, 11, 22));
      expect(bounds.startDate, '2026-11-16');
      expect(bounds.endDate, '2026-11-22');
    });

    test('picks daily deterministically and avoids yesterday template', () {
      final dailyTemplates = templates
          .where((t) => t.period == GamificationConstants.periodDaily)
          .toList();

      final firstPick = scheduler.pickDailyTemplate(
        dateKey: '2026-11-22',
        dailyTemplates: dailyTemplates,
      );
      final secondPick = scheduler.pickDailyTemplate(
        dateKey: '2026-11-22',
        dailyTemplates: dailyTemplates,
      );
      expect(firstPick.id, secondPick.id);

      final rotatedPick = scheduler.pickDailyTemplate(
        dateKey: '2026-11-22',
        dailyTemplates: dailyTemplates,
        yesterdayTemplateId: firstPick.id,
      );
      expect(rotatedPick.id, isNot(firstPick.id));
    });

    test(
      'picks least-trained category in last 14 days with canonical tiebreak',
      () {
        final today = DateTime(2026, 11, 22);
        final sessions = [
          SessionAnalyticsRecord(
            id: 's1',
            localDate: '2026-11-21',
            status: 'completed',
            activeSeconds: 600,
            drillsCompleted: 7,
            xpEarned: 90,
            drillResults: [
              for (final cat in GamificationConstants.allCategories)
                if (cat != 'footwork')
                  DrillAnalyticsRecord(
                    drillId: 'd_$cat',
                    drillName: cat,
                    category: cat,
                    status: 'completed',
                    activeSeconds: 60,
                  ),
            ],
          ),
          // Older than 14 days should be ignored
          const SessionAnalyticsRecord(
            id: 's_old',
            localDate: '2026-11-01',
            status: 'completed',
            activeSeconds: 300,
            drillsCompleted: 3,
            xpEarned: 50,
            drillResults: [
              DrillAnalyticsRecord(
                drillId: 'd_fw',
                drillName: 'Footwork',
                category: 'footwork',
                status: 'completed',
                activeSeconds: 100,
              ),
            ],
          ),
        ];

        expect(
          scheduler.pickLeastTrainedCategory(
            today: today,
            recentSessions: sessions,
          ),
          'footwork',
        );

        // Tie break when all categories have 0 drills -> first canonical category
        expect(
          scheduler.pickLeastTrainedCategory(today: today, recentSessions: []),
          GamificationConstants.allCategories.first,
        );
      },
    );

    test(
      'ensureCurrent generates 1 daily + 2 weekly challenges and is idempotent',
      () {
        final now = DateTime(2026, 11, 22, 10, 30);
        final created = scheduler.ensureCurrent(
          now: now,
          templates: templates,
          existingInstances: [],
          recentSessions: [],
        );

        expect(created.length, 3);
        expect(
          created
              .where((c) => c.period == GamificationConstants.periodDaily)
              .length,
          1,
        );
        final weeklies = created
            .where((c) => c.period == GamificationConstants.periodWeekly)
            .toList();
        expect(weeklies.length, 2);
        expect(
          weeklies.any(
            (c) => c.metric == GamificationConstants.metricCategoryDrills,
          ),
          isTrue,
        );
        expect(
          weeklies.any(
            (c) => c.metric != GamificationConstants.metricCategoryDrills,
          ),
          isTrue,
        );

        final secondCall = scheduler.ensureCurrent(
          now: now,
          templates: templates,
          existingInstances: created,
          recentSessions: [],
        );
        expect(secondCall, isEmpty);
      },
    );
  });

  group('ChallengeEvaluator', () {
    const sessions = [
      SessionAnalyticsRecord(
        id: 's1',
        localDate: '2026-11-16',
        status: 'completed',
        activeSeconds: 900, // 15 min
        drillsCompleted: 3,
        xpEarned: 75,
        drillResults: [
          DrillAnalyticsRecord(
            drillId: 'd1',
            drillName: 'Form',
            category: 'shooting',
            status: 'completed',
            activeSeconds: 300,
          ),
          DrillAnalyticsRecord(
            drillId: 'd2',
            drillName: 'Catch & Shoot',
            category: 'shooting',
            status: 'completed',
            activeSeconds: 300,
          ),
          DrillAnalyticsRecord(
            drillId: 'd3',
            drillName: 'Cone Dribble',
            category: 'ball_handling',
            status: 'completed',
            activeSeconds: 300,
          ),
          DrillAnalyticsRecord(
            drillId: 'd4',
            drillName: 'Skipped Drill',
            category: 'shooting',
            status: 'skipped',
            activeSeconds: 0,
          ),
        ],
      ),
      SessionAnalyticsRecord(
        id: 's2',
        localDate: '2026-11-16', // same day as s1
        status: 'partial',
        activeSeconds: 300, // 5 min
        drillsCompleted: 1,
        xpEarned: 12,
        drillResults: [
          DrillAnalyticsRecord(
            drillId: 'd5',
            drillName: 'Layups',
            category: 'finishing',
            status: 'completed',
            activeSeconds: 300,
          ),
        ],
      ),
      SessionAnalyticsRecord(
        id: 's3',
        localDate: '2026-11-18',
        status: 'completed',
        activeSeconds: 1200, // 20 min
        drillsCompleted: 2,
        xpEarned: 80,
        drillResults: [
          DrillAnalyticsRecord(
            drillId: 'd6',
            drillName: 'Free Throws',
            category: 'shooting',
            status: 'completed',
            activeSeconds: 600,
          ),
          DrillAnalyticsRecord(
            drillId: 'd7',
            drillName: 'Slides',
            category: 'defense',
            status: 'completed',
            activeSeconds: 600,
          ),
        ],
      ),
      // Out of weekly range (2026-11-15 is prior Sunday)
      SessionAnalyticsRecord(
        id: 's_out',
        localDate: '2026-11-15',
        status: 'completed',
        activeSeconds: 1800,
        drillsCompleted: 5,
        xpEarned: 100,
        drillResults: [],
      ),
    ];

    ChallengeInstanceSpec buildChallenge({
      required String metric,
      required int target,
      String? category,
      DateTime? completedAt,
      String startDate = '2026-11-16',
      String endDate = '2026-11-22',
    }) {
      return ChallengeInstanceSpec(
        id: 'c_$metric',
        templateId: 't_$metric',
        period: GamificationConstants.periodWeekly,
        periodKey: '2026-W47',
        startDate: startDate,
        endDate: endDate,
        metric: metric,
        category: category,
        target: target,
        rewardXp: 120,
        completedAt: completedAt,
      );
    }

    test('evaluates all 6 challenge metrics accurately', () {
      final results = evaluator.evaluateAll(
        challenges: [
          buildChallenge(
            metric: GamificationConstants.metricWorkouts,
            target: 3,
          ),
          buildChallenge(
            metric: GamificationConstants.metricActiveMinutes,
            target: 40,
          ),
          buildChallenge(
            metric: GamificationConstants.metricDrills,
            target: 10,
          ),
          buildChallenge(
            metric: GamificationConstants.metricCategoryDrills,
            category: 'shooting',
            target: 5,
          ),
          buildChallenge(
            metric: GamificationConstants.metricDistinctDays,
            target: 3,
          ),
          buildChallenge(
            metric: GamificationConstants.metricWorkoutXp,
            target: 200,
          ),
        ],
        sessions: sessions,
      );

      // workouts: s1, s2, s3 = 3 -> completed
      expect(results[0].currentProgress, 3);
      expect(results[0].isCompleted, isTrue);
      expect(results[0].newlyCompleted, isTrue);

      // activeMinutes: (900 + 300 + 1200) / 60 = 40 -> completed
      expect(results[1].currentProgress, 40);
      expect(results[1].isCompleted, isTrue);

      // drills: 3 + 1 + 2 = 6 / 10 (skipped excluded)
      expect(results[2].currentProgress, 6);
      expect(results[2].isCompleted, isFalse);
      expect(results[2].progressFraction, closeTo(0.6, 0.001));

      // categoryDrills(shooting): 2 + 0 + 1 = 3 / 5
      expect(results[3].currentProgress, 3);
      expect(results[3].isCompleted, isFalse);

      // distinctDays: 2026-11-16, 2026-11-18 = 2 / 3
      expect(results[4].currentProgress, 2);
      expect(results[4].isCompleted, isFalse);

      // workoutXp: 75 + 12 + 80 = 167 / 200
      expect(results[5].currentProgress, 167);
      expect(results[5].isCompleted, isFalse);
    });

    test('does not mark already completed challenge as newlyCompleted', () {
      final alreadyDone = buildChallenge(
        metric: GamificationConstants.metricWorkouts,
        target: 1,
        completedAt: DateTime(2026, 11, 16),
      );
      final result = evaluator.evaluate(
        challenge: alreadyDone,
        sessions: sessions,
      );

      expect(result.isCompleted, isTrue);
      expect(result.newlyCompleted, isFalse);
      expect(result.progressFraction, 1.0);
    });

    test('identifies expired incomplete challenges only after endDate', () {
      final incomplete = buildChallenge(
        metric: GamificationConstants.metricWorkouts,
        target: 5,
        endDate: '2026-11-22',
      );
      expect(
        evaluator.isExpired(
          challenge: incomplete,
          todayLocalDate: '2026-11-22',
        ),
        isFalse,
      );
      expect(
        evaluator.isExpired(
          challenge: incomplete,
          todayLocalDate: '2026-11-23',
        ),
        isTrue,
      );

      final completed = incomplete.copyWith(
        completedAt: DateTime(2026, 11, 20),
      );
      expect(
        evaluator.isExpired(challenge: completed, todayLocalDate: '2026-11-23'),
        isFalse,
      );
    });
  });
}

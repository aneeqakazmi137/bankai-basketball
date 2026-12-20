import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bankai_basketball/core/theme/app_theme.dart';
import 'package:bankai_basketball/features/challenges/models/challenge_models.dart';
import 'package:bankai_basketball/features/challenges/providers/challenges_providers.dart';
import 'package:bankai_basketball/features/challenges/screens/challenges_screen.dart';
import 'package:bankai_basketball/features/home/models/home_dashboard_data.dart';
import 'package:bankai_basketball/features/home/providers/home_providers.dart';
import 'package:bankai_basketball/features/home/screens/home_screen.dart';
import 'package:bankai_basketball/features/progress/models/progress_models.dart';
import 'package:bankai_basketball/features/progress/providers/progress_providers.dart';
import 'package:bankai_basketball/features/progress/screens/progress_screen.dart';
import 'package:bankai_basketball/features/progress/screens/session_detail_screen.dart';

class _TestHomeDashboardNotifier extends HomeDashboardNotifier {
  _TestHomeDashboardNotifier(this._data);
  final HomeDashboardData _data;

  @override
  Future<HomeDashboardData> build() async => _data;
}

class _TestSnapshotNotifier extends ActiveSessionSnapshotNotifier {
  _TestSnapshotNotifier(this._snapshot);
  final ActiveSessionSnapshot? _snapshot;

  @override
  Future<ActiveSessionSnapshot?> build() async => _snapshot;
}

class _TestChallengesNotifier extends ChallengesNotifier {
  _TestChallengesNotifier(this._state);
  final ChallengesState _state;

  @override
  Future<ChallengesState> build() async => _state;
}

class _TestProgressAnalyticsNotifier extends ProgressAnalyticsNotifier {
  _TestProgressAnalyticsNotifier(this._builder);
  final ProgressAnalyticsData Function(ProgressRange range) _builder;

  @override
  Future<ProgressAnalyticsData> build() async {
    final range = ref.watch(progressRangeProvider);
    return _builder(range);
  }
}

Widget _wrapWithApp(
  Widget child, {
  List<dynamic> overrides = const [],
  ThemeMode themeMode = ThemeMode.dark,
}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: child,
    ),
  );
}

void main() {
  group('HomeScreen', () {
    testWidgets(
      'renders new-user empty state with Complete your first workout prompt',
      (tester) async {
        await tester.pumpWidget(
          _wrapWithApp(
            const HomeScreen(),
            themeMode: ThemeMode.light,
            overrides: [
              homeDashboardProvider.overrideWith(
                () => _TestHomeDashboardNotifier(HomeDashboardData.empty()),
              ),
              activeSessionSnapshotProvider.overrideWith(
                () => _TestSnapshotNotifier(null),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Complete your first workout'), findsOneWidget);
        expect(find.text('LEVEL 1 • SEALED'), findsOneWidget);
        expect(find.text('0 / 100 XP'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('No workouts logged yet'),
          200,
        );
        expect(find.text('No workouts logged yet'), findsOneWidget);
      },
    );

    testWidgets('renders populated state and fresh Resume Workout banner', (
      tester,
    ) async {
      final now = DateTime.now();
      final populated = HomeDashboardData(
        playerName: 'Ichigo',
        avatarId: 1,
        level: 4,
        rankTitle: 'Awakened',
        currentLevelXp: 180,
        xpToNextLevel: 250,
        totalXp: 680,
        currentStreakDays: 5,
        weeklySessionsCompleted: 3,
        weeklyGoalSessions: 4,
        weeklyMinutesByDay: const [20, 0, 25, 15, 0, 0, 0],
        todayIndex: 3,
        todayWorkout: const RecommendedWorkoutSummary(
          id: 'w1',
          title: 'Handle Foundations',
          category: 'Ball Handling',
          difficulty: 'Intermediate',
          durationMinutes: 20,
          drillsCount: 4,
          description: 'Tight handles and speed.',
        ),
        activeChallenge: const HomeChallengePreview(
          id: 'c1',
          typeLabel: 'DAILY CHALLENGE',
          title: 'Show Up',
          description: 'Complete 1 workout session today.',
          currentValue: 1,
          targetValue: 1,
          rewardXp: 30,
        ),
        recentSessions: [
          HomeSessionPreview(
            id: 's1',
            title: 'Fastbreak Conditioning',
            category: 'Conditioning',
            completedAt: now.subtract(const Duration(days: 1)),
            durationMinutes: 22,
            drillsCompleted: 4,
            xpEarned: 96,
          ),
        ],
      );

      final freshSnapshot = ActiveSessionSnapshot(
        sessionId: 'snap-1',
        workoutId: 'w1',
        workoutName: 'Mid-Range Mastery',
        category: 'Shooting',
        currentDrillIndex: 1,
        totalDrills: 4,
        currentSet: 2,
        accumulatedActiveSeconds: 325,
        savedAt: now.subtract(const Duration(minutes: 10)),
      );

      await tester.pumpWidget(
        _wrapWithApp(
          const HomeScreen(),
          overrides: [
            homeDashboardProvider.overrideWith(
              () => _TestHomeDashboardNotifier(populated),
            ),
            activeSessionSnapshotProvider.overrideWith(
              () => _TestSnapshotNotifier(freshSnapshot),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('WORKOUT IN PROGRESS'), findsOneWidget);
      expect(find.text('Mid-Range Mastery'), findsOneWidget);
      expect(find.text('RESUME WORKOUT'), findsOneWidget);
      expect(find.text('Ichigo'), findsOneWidget);
      expect(find.text('LEVEL 4 • AWAKENED'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('680'), 200);
      expect(find.text('680'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('60 MINUTES TOTAL'), 200);
      expect(find.text('60 MINUTES TOTAL'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Fastbreak Conditioning'), 200);
      expect(find.text('Fastbreak Conditioning'), findsOneWidget);
      expect(find.text('Complete your first workout'), findsNothing);

      // Discard removes the resume banner
      await tester.scrollUntilVisible(find.text('DISCARD'), -200);
      await tester.ensureVisible(find.text('DISCARD'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DISCARD'));
      await tester.pumpAndSettle();
      expect(find.text('WORKOUT IN PROGRESS'), findsNothing);
    });

    testWidgets(
      'renders stale (>24h) session banner with Save Partial and Discard',
      (tester) async {
        final staleSnapshot = ActiveSessionSnapshot(
          sessionId: 'snap-old',
          workoutId: 'w1',
          workoutName: 'Old Footwork Session',
          category: 'Footwork',
          currentDrillIndex: 2,
          totalDrills: 5,
          currentSet: 1,
          accumulatedActiveSeconds: 480,
          savedAt: DateTime.now().subtract(const Duration(hours: 30)),
        );

        await tester.pumpWidget(
          _wrapWithApp(
            const HomeScreen(),
            overrides: [
              homeDashboardProvider.overrideWith(
                () => _TestHomeDashboardNotifier(HomeDashboardData.empty()),
              ),
              activeSessionSnapshotProvider.overrideWith(
                () => _TestSnapshotNotifier(staleSnapshot),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('INCOMPLETE SESSION (>24H OLD)'), findsOneWidget);
        expect(find.text('SAVE PARTIAL'), findsOneWidget);
        expect(find.text('DISCARD'), findsOneWidget);

        await tester.tap(find.text('SAVE PARTIAL'));
        await tester.pumpAndSettle();
        expect(find.text('INCOMPLETE SESSION (>24H OLD)'), findsNothing);
      },
    );
  });

  group('ChallengesScreen', () {
    testWidgets('renders empty state when no challenges exist', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const ChallengesScreen(),
          overrides: [
            challengesProvider.overrideWith(
              () => _TestChallengesNotifier(const ChallengesState()),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No challenges yet'), findsOneWidget);
    });

    testWidgets(
      'renders active (daily + 2 weekly), completed, and expired challenges',
      (tester) async {
        const populated = ChallengesState(
          active: [
            ChallengeItem(
              id: 'd1',
              title: 'Show Up',
              description: 'Complete 1 workout today.',
              period: ChallengePeriod.daily,
              status: ChallengeStatus.active,
              currentProgress: 0,
              targetValue: 1,
              unitLabel: 'workout',
              rewardXp: 30,
              periodLabel: 'Resets in 6h',
            ),
            ChallengeItem(
              id: 'w1',
              title: 'Court Time',
              description: 'Log 60 minutes this week.',
              period: ChallengePeriod.weekly,
              status: ChallengeStatus.active,
              currentProgress: 25,
              targetValue: 60,
              unitLabel: 'min',
              rewardXp: 75,
              periodLabel: 'Ends Sunday',
            ),
            ChallengeItem(
              id: 'w2',
              title: 'Sharp Shooter',
              description: 'Complete 3 Shooting drills.',
              period: ChallengePeriod.weekly,
              status: ChallengeStatus.active,
              currentProgress: 1,
              targetValue: 3,
              unitLabel: 'drills',
              rewardXp: 60,
              periodLabel: 'Ends Sunday',
              category: 'Shooting',
            ),
          ],
          completed: [
            ChallengeItem(
              id: 'c1',
              title: 'Warmup Warrior',
              description: 'Finish 2 drills in one session.',
              period: ChallengePeriod.daily,
              status: ChallengeStatus.completed,
              currentProgress: 2,
              targetValue: 2,
              unitLabel: 'drills',
              rewardXp: 40,
              periodLabel: 'Completed today',
            ),
          ],
          expired: [
            ChallengeItem(
              id: 'e1',
              title: 'Weekend Grind',
              description: 'Train 45 minutes last week.',
              period: ChallengePeriod.weekly,
              status: ChallengeStatus.expired,
              currentProgress: 20,
              targetValue: 45,
              unitLabel: 'min',
              rewardXp: 80,
              periodLabel: 'Expired last week',
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            const ChallengesScreen(),
            themeMode: ThemeMode.light,
            overrides: [
              challengesProvider.overrideWith(
                () => _TestChallengesNotifier(populated),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('1 Daily • 2 Weekly Active'), findsOneWidget);
        expect(find.text('ACTIVE CHALLENGES'), findsOneWidget);
        expect(find.text('Show Up'), findsOneWidget);
        expect(find.text('Court Time'), findsOneWidget);
        expect(find.text('35 min remaining'), findsOneWidget);
        expect(find.text('+75 XP'), findsOneWidget);

        await tester.scrollUntilVisible(find.text('EXPIRED'), 200);
        expect(find.text('COMPLETED'), findsOneWidget);
        expect(find.text('Warmup Warrior'), findsOneWidget);
        expect(find.text('EXPIRED'), findsOneWidget);
        expect(find.text('Weekend Grind'), findsOneWidget);
      },
    );
  });

  group('ProgressScreen & SessionDetailScreen', () {
    testWidgets('renders empty state and switches range selector', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const ProgressScreen(),
          overrides: [
            progressAnalyticsProvider.overrideWith(
              () => _TestProgressAnalyticsNotifier(
                (range) => ProgressAnalyticsData.empty(range: range),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your progress dashboard'), findsOneWidget);
      expect(find.text('START TRAINING'), findsOneWidget);
      expect(find.text('WEEK'), findsOneWidget);
      expect(find.text('MONTH'), findsOneWidget);
      expect(find.text('ALL'), findsOneWidget);

      await tester.tap(find.text('MONTH'));
      await tester.pumpAndSettle();
      expect(find.text('Your progress dashboard'), findsOneWidget);
    });

    testWidgets(
      'renders populated analytics, personal records without fake metrics, and opens SessionDetailScreen',
      (tester) async {
        final now = DateTime(2026, 12, 12, 14, 30);
        final calendar = List<DailyActivityCell>.generate(35, (i) {
          return DailyActivityCell(
            date: now.subtract(Duration(days: 34 - i)),
            minutes: i % 3 == 0 ? 20 : 0,
            sessions: i % 3 == 0 ? 1 : 0,
          );
        });

        final populated = ProgressAnalyticsData(
          range: ProgressRange.week,
          totalWorkouts: 4,
          totalMinutes: 85,
          totalXp: 360,
          currentStreakDays: 3,
          bestStreakDays: 6,
          barChartLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
          barChartMinutes: const [20, 0, 25, 20, 0, 20, 0],
          activityCalendar: calendar,
          categoryDistribution: const [
            CategoryDistributionItem(
              category: 'shooting',
              displayName: 'Shooting',
              minutes: 50,
              sessions: 2,
              percentage: 0.59,
            ),
            CategoryDistributionItem(
              category: 'ball_handling',
              displayName: 'Ball Handling',
              minutes: 35,
              sessions: 2,
              percentage: 0.41,
            ),
          ],
          // Only bestShootingPercentage and bestStreakDays populated;
          // bestRepsInDrill and longestSessionMinutes intentionally null.
          personalRecords: const PersonalRecordsData(
            bestShootingPercentage: 0.85,
            bestShootingMakesAttempts: '17/20',
            bestStreakDays: 6,
          ),
          workoutHistory: [
            WorkoutHistoryEntry(
              sessionId: 'sess-1',
              workoutName: 'Spot-Up Shooting Lab',
              category: 'Shooting',
              startedAt: now,
              durationMinutes: 25,
              totalActiveSeconds: 1500,
              xpEarned: 110,
              completedDrillsCount: 3,
              totalDrillsCount: 3,
              drills: const [
                DrillLogSummary(
                  drillId: 'd-shoot',
                  drillName: 'Corner Catch & Shoot',
                  category: 'Shooting',
                  isCompleted: true,
                  plannedSets: 3,
                  actualSets: 3,
                  actualTarget: 20,
                  activeSeconds: 420,
                  makes: 17,
                  attempts: 20,
                ),
              ],
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapWithApp(
            const ProgressScreen(),
            themeMode: ThemeMode.dark,
            overrides: [
              progressAnalyticsProvider.overrideWith(
                () => _TestProgressAnalyticsNotifier((_) => populated),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('85'), findsOneWidget);
        expect(find.text('360'), findsOneWidget);
        expect(find.text('WEEKLY MINUTES'), findsOneWidget);
        expect(find.text('35-DAY ACTIVITY'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('PERSONAL RECORDS'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('CATEGORY DISTRIBUTION'), findsOneWidget);
        expect(find.text('Shooting'), findsOneWidget);
        expect(find.text('PERSONAL RECORDS'), findsOneWidget);
        expect(find.text('85%'), findsOneWidget);
        expect(find.text('17/20'), findsOneWidget);
        expect(find.text('Best Drill Reps'), findsNothing);
        expect(find.text('Longest Session'), findsNothing);

        await tester.scrollUntilVisible(
          find.text('Spot-Up Shooting Lab'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Spot-Up Shooting Lab'));
        await tester.pumpAndSettle();

        expect(find.byType(SessionDetailScreen), findsOneWidget);
        expect(find.text('Session Details'), findsOneWidget);
        expect(find.text('Corner Catch & Shoot'), findsOneWidget);
        expect(find.textContaining('17/20 (85%)'), findsOneWidget);
      },
    );
  });
}

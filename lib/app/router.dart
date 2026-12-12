import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/app/shell_scaffold.dart';
import 'package:bankai_basketball/features/home/screens/home_screen.dart';
import 'package:bankai_basketball/features/train/screens/drill_detail_screen.dart';
import 'package:bankai_basketball/features/train/screens/train_screen.dart';
import 'package:bankai_basketball/features/challenges/screens/challenges_screen.dart';
import 'package:bankai_basketball/features/progress/screens/progress_screen.dart';
import 'package:bankai_basketball/features/profile/screens/profile_screen.dart';

import 'package:bankai_basketball/features/workout/screens/workout_runner_screen.dart';
import 'package:bankai_basketball/features/workout/screens/workout_summary_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Router configuration for BANKAI BASKETBALL using GoRouter.
///
/// Follows PRD section 10 and AGENTS.md section 4.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    // Standalone Fullscreen Routes (Outside Shell)
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/workout/runner',
      builder: (context, state) => const WorkoutRunnerScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/workout/summary',
      builder: (context, state) => const WorkoutSummaryScreen(),
    ),

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ShellScaffold(navigationShell: navigationShell);
      },
      branches: [
        // Tab 1: Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: HomeScreen()),
            ),
          ],
        ),

        // Tab 2: Train
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/train',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: TrainScreen()),
              routes: [
                GoRoute(
                  path: 'drill/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id'] ?? '';
                    return DrillDetailScreen(drillId: id);
                  },
                ),
              ],
            ),
          ],
        ),

        // Tab 3: Challenges
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/challenges',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ChallengesScreen()),
            ),
          ],
        ),

        // Tab 4: Progress
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/progress',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ProgressScreen()),
            ),
          ],
        ),

        // Tab 5: Profile
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ProfileScreen()),
            ),
          ],
        ),
      ],
    ),
  ],
);

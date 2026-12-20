import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/app/app_providers.dart';
import 'package:bankai_basketball/app/shell_scaffold.dart';
import 'package:bankai_basketball/features/challenges/screens/challenges_screen.dart';
import 'package:bankai_basketball/features/home/screens/home_screen.dart';
import 'package:bankai_basketball/features/onboarding/screens/onboarding_screen.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/profile/screens/achievements_screen.dart';
import 'package:bankai_basketball/features/profile/screens/edit_profile_screen.dart';
import 'package:bankai_basketball/features/profile/screens/profile_screen.dart';
import 'package:bankai_basketball/features/profile/screens/settings_screen.dart';
import 'package:bankai_basketball/features/profile/screens/xp_rules_screen.dart';
import 'package:bankai_basketball/features/progress/screens/progress_screen.dart';
import 'package:bankai_basketball/features/progress/screens/session_detail_screen.dart';
import 'package:bankai_basketball/features/train/screens/category_detail_screen.dart';
import 'package:bankai_basketball/features/train/screens/drill_detail_screen.dart';
import 'package:bankai_basketball/features/train/screens/train_screen.dart';
import 'package:bankai_basketball/features/train/screens/workout_detail_screen.dart';
import 'package:bankai_basketball/features/workout/screens/workout_runner_screen.dart';
import 'package:bankai_basketball/features/workout/screens/workout_summary_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Fade and lift transition used for pushed detail screens.
Page<void> _fadePage(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

List<RouteBase> _buildRoutes(GlobalKey<NavigatorState> rootKey) => [
  GoRoute(
    parentNavigatorKey: rootKey,
    path: '/onboarding',
    builder: (context, state) => const OnboardingScreen(),
  ),
  GoRoute(
    parentNavigatorKey: rootKey,
    path: '/workout/runner',
    builder: (context, state) => const WorkoutRunnerScreen(),
  ),
  GoRoute(
    parentNavigatorKey: rootKey,
    path: '/workout/summary',
    builder: (context, state) => const WorkoutSummaryScreen(),
  ),
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) {
      return ShellScaffold(navigationShell: navigationShell);
    },
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/train',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TrainScreen()),
            routes: [
              GoRoute(
                path: 'category/:category',
                pageBuilder: (context, state) => _fadePage(
                  CategoryDetailScreen(
                    categoryId: state.pathParameters['category'] ?? '',
                  ),
                  state,
                ),
              ),
              GoRoute(
                path: 'drill/:id',
                pageBuilder: (context, state) => _fadePage(
                  DrillDetailScreen(drillId: state.pathParameters['id'] ?? ''),
                  state,
                ),
              ),
              GoRoute(
                path: 'workout/:id',
                pageBuilder: (context, state) => _fadePage(
                  WorkoutDetailScreen(
                    workoutId: state.pathParameters['id'] ?? '',
                  ),
                  state,
                ),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/challenges',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ChallengesScreen()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/progress',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProgressScreen()),
            routes: [
              GoRoute(
                path: 'session/:id',
                pageBuilder: (context, state) => _fadePage(
                  SessionDetailScreen(
                    sessionId: state.pathParameters['id'] ?? '',
                  ),
                  state,
                ),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfileScreen()),
            routes: [
              GoRoute(
                path: 'edit',
                pageBuilder: (context, state) =>
                    _fadePage(const EditProfileScreen(), state),
              ),
              GoRoute(
                path: 'achievements',
                pageBuilder: (context, state) =>
                    _fadePage(const AchievementsScreen(), state),
              ),
              GoRoute(
                path: 'settings',
                pageBuilder: (context, state) =>
                    _fadePage(const SettingsScreen(), state),
                routes: [
                  GoRoute(
                    path: 'xp-rules',
                    pageBuilder: (context, state) =>
                        _fadePage(const XpRulesScreen(), state),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];

/// Reactive GoRouter provider supporting onboarding redirect when enabled.
final appRouterProvider = Provider<GoRouter>((ref) {
  final gateEnabled = ref.watch(onboardingGateEnabledProvider);
  final refreshNotifier = ValueNotifier<int>(0);

  if (gateEnabled) {
    ref.listen<AsyncValue<dynamic>>(profileProvider, (_, _) {
      refreshNotifier.value += 1;
    });
  }

  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      if (!gateEnabled) return null;
      final profileAsync = ref.read(profileProvider);
      if (profileAsync.isLoading) return null;
      final hasProfile = profileAsync.value != null;
      final onOnboarding = state.matchedLocation == '/onboarding';

      if (!hasProfile && !onOnboarding) {
        return '/onboarding';
      }
      if (hasProfile && onOnboarding) {
        return '/home';
      }
      return null;
    },
    routes: _buildRoutes(_rootNavigatorKey),
  );

  ref.onDispose(router.dispose);
  return router;
});

/// Static router fallback for tests or direct usage.
final GoRouter appRouter = GoRouter(
  navigatorKey: GlobalKey<NavigatorState>(),
  initialLocation: '/home',
  routes: _buildRoutes(GlobalKey<NavigatorState>()),
);

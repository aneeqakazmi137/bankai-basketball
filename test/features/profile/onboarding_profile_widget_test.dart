import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bankai_basketball/core/theme/app_theme.dart';
import 'package:bankai_basketball/data/repositories/profile_repository.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';
import 'package:bankai_basketball/features/onboarding/screens/onboarding_screen.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/profile/screens/achievements_screen.dart';
import 'package:bankai_basketball/features/profile/screens/profile_screen.dart';
import 'package:bankai_basketball/features/profile/screens/settings_screen.dart';

void main() {
  Widget wrapWithApp({
    required Widget child,
    required ProfileRepository repository,
    ThemeMode themeMode = ThemeMode.dark,
  }) {
    return ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: child,
      ),
    );
  }

  testWidgets('Onboarding flow validates username and creates profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = InMemoryProfileRepository();
    var completed = false;

    await tester.pumpWidget(
      wrapWithApp(
        repository: repo,
        child: OnboardingScreen(onCompleted: () => completed = true),
      ),
    );
    await tester.pumpAndSettle();

    // Step 0: Intro
    expect(find.text('BANKAI BASKETBALL'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_get_started_btn')));
    await tester.pumpAndSettle();

    // Step 1: Username validation & emblem selection
    await tester.enterText(
      find.byKey(const Key('onboarding_username_field')),
      'ab',
    );
    await tester.tap(find.byKey(const Key('onboarding_next_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Username must be at least 3 characters'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('onboarding_username_field')),
      'CourtShadow',
    );
    await tester.tap(find.byKey(const Key('avatar_option_crown')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_next_btn')));
    await tester.pumpAndSettle();

    // Step 2: Skill level & optional position
    await tester.tap(find.byKey(const Key('skill_option_intermediate')));
    await tester.tap(find.byKey(const Key('position_chip_PG')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_next_btn')));
    await tester.pumpAndSettle();

    // Step 3: Weekly goal & training focus
    expect(find.byKey(const Key('weekly_goal_value')), findsOneWidget);
    await tester.tap(find.byKey(const Key('weekly_goal_increment')));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_complete_btn')));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    final saved = await repo.getProfile();
    expect(saved, isNotNull);
    expect(saved!.username, 'CourtShadow');
    expect(saved.avatarId, 'crown');
    expect(saved.skillLevel, 'intermediate');
    expect(saved.position, 'PG');
    expect(saved.weeklyGoalSessions, 4);
  });

  testWidgets(
    'ProfileScreen displays summary and EditProfileScreen updates it',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryProfileRepository(
        initialProfile: PlayerProfile(
          userId: 'u1',
          username: 'RimRunner',
          avatarId: 'blade',
          skillLevel: 'beginner',
          position: 'SG',
          weeklyGoalSessions: 3,
          trainingGoals: const ['shooting'],
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );

      await tester.pumpWidget(
        wrapWithApp(
          repository: repo,
          themeMode: ThemeMode.light,
          child: const ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RimRunner'), findsOneWidget);
      expect(find.text('Beginner • SG'), findsOneWidget);

      // Navigate to EditProfileScreen
      await tester.tap(find.byKey(const Key('profile_edit_btn')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('edit_profile_username_field')),
        'SkyWalker',
      );
      await tester.tap(find.byKey(const Key('edit_skill_advanced')));
      await tester.tap(find.byKey(const Key('edit_goal_increment')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('edit_profile_save_btn')),
      );
      await tester.tap(find.byKey(const Key('edit_profile_save_btn')));
      await tester.pumpAndSettle();

      // Returned to ProfileScreen with updated info
      expect(find.text('SkyWalker'), findsOneWidget);
      expect(find.text('Advanced • SG'), findsOneWidget);
      expect((await repo.getProfile())?.weeklyGoalSessions, 4);
    },
  );

  testWidgets('AchievementsScreen renders locked and unlocked badges', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = InMemoryProfileRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repo),
          unlockedAchievementsProvider.overrideWithValue({
            'first_step': DateTime(2026, 3, 10),
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const AchievementsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 / 17 UNLOCKED'), findsOneWidget);
    expect(find.text('First Step'), findsOneWidget);
    expect(find.text('Five Strong'), findsOneWidget);

    await tester.tap(find.text('Unlocked (1)'));
    await tester.pumpAndSettle();
    expect(find.text('First Step'), findsOneWidget);
    expect(find.text('Five Strong'), findsNothing);
  });

  testWidgets(
    'SettingsScreen switches theme, opens XP rules, exports JSON, and enforces typed RESET confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = InMemoryProfileRepository(
        initialProfile: PlayerProfile(
          userId: 'u1',
          username: 'TestHooper',
          avatarId: 'hoop',
          skillLevel: 'intermediate',
          weeklyGoalSessions: 4,
          themeMode: 'system',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );

      var resetTriggered = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [profileRepositoryProvider.overrideWithValue(repo)],
          child: Consumer(
            builder: (context, ref, _) {
              final themeMode = ref.watch(themeModeProvider);
              return MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                home: SettingsScreen(onDataReset: () => resetTriggered = true),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch theme mode to Dark
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect((await repo.getProfile())?.themeMode, 'dark');

      // Open XP & Rank Rules screen
      await tester.tap(find.byKey(const Key('settings_xp_rules_tile')));
      await tester.pumpAndSettle();
      expect(find.text('XP & Rank Rules'), findsOneWidget);
      expect(find.text('+10 XP'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.text('250 XP / DAY'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(find.text('Bankai'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Export JSON
      await tester.ensureVisible(
        find.byKey(const Key('settings_export_json_btn')),
      );
      await tester.tap(find.byKey(const Key('settings_export_json_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Exported JSON Data'), findsOneWidget);
      expect(find.textContaining('TestHooper'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Two-step Reset confirmation
      await tester.ensureVisible(
        find.byKey(const Key('settings_reset_data_btn')),
      );
      await tester.tap(find.byKey(const Key('settings_reset_data_btn')));
      await tester.pumpAndSettle();

      // Step 1 dialog
      expect(find.text('Reset All Training Data?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reset_step1_continue_btn')));
      await tester.pumpAndSettle();

      // Step 2 dialog: button disabled until exact "RESET" is typed
      expect(find.text('Type RESET to Confirm'), findsOneWidget);
      ElevatedButton eraseButton = tester.widget(
        find.byKey(const Key('reset_final_confirm_btn')),
      );
      expect(eraseButton.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('reset_confirm_text_field')),
        'reset',
      );
      await tester.pumpAndSettle();
      eraseButton = tester.widget(
        find.byKey(const Key('reset_final_confirm_btn')),
      );
      expect(eraseButton.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('reset_confirm_text_field')),
        'RESET',
      );
      await tester.pumpAndSettle();
      eraseButton = tester.widget(
        find.byKey(const Key('reset_final_confirm_btn')),
      );
      expect(eraseButton.onPressed, isNotNull);

      await tester.tap(find.byKey(const Key('reset_final_confirm_btn')));
      await tester.pumpAndSettle();

      expect(resetTriggered, isTrue);
      expect(await repo.getProfile(), isNull);
    },
  );
}

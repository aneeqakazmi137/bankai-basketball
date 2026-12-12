import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bankai_basketball/data/repositories/profile_repository.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';

class _FakeStorageBackend implements ProfileStorageBackend {
  PlayerProfile? stored;
  bool cleared = false;

  @override
  Future<PlayerProfile?> loadProfile() async => stored;

  @override
  Future<void> upsertProfile(PlayerProfile profile) async {
    stored = profile;
    cleared = false;
  }

  @override
  Future<void> updateThemeMode(String themeMode) async {
    if (stored != null) {
      stored = stored!.copyWith(themeMode: themeMode);
    }
  }

  @override
  Future<void> updateWeeklyGoal(int weeklyGoalSessions) async {
    if (stored != null) {
      stored = stored!.copyWith(weeklyGoalSessions: weeklyGoalSessions);
    }
  }

  @override
  Future<void> clearAllTables() async {
    stored = null;
    cleared = true;
  }

  @override
  Future<Map<String, dynamic>> exportDatabaseTables() async {
    return {'sessions': [], 'xpEvents': []};
  }
}

void main() {
  group('ProfileValidation', () {
    test('validates username length 3-20 characters after trim', () {
      expect(ProfileValidation.validateUsername(null), isNotNull);
      expect(ProfileValidation.validateUsername(''), isNotNull);
      expect(ProfileValidation.validateUsername('   '), isNotNull);
      expect(ProfileValidation.validateUsername('ab'), isNotNull);
      expect(ProfileValidation.validateUsername(' a '), isNotNull);
      expect(ProfileValidation.validateUsername('a' * 21), isNotNull);

      expect(ProfileValidation.validateUsername('abc'), isNull);
      expect(ProfileValidation.validateUsername('  Hooper  '), isNull);
      expect(ProfileValidation.validateUsername('a' * 20), isNull);
      expect(ProfileValidation.isValidUsername('Kuroko'), isTrue);
      expect(ProfileValidation.isValidUsername('ab'), isFalse);
    });

    test('validates weeklyGoal between 1 and 7 inclusive', () {
      expect(ProfileValidation.validateWeeklyGoal(null), isNotNull);
      expect(ProfileValidation.validateWeeklyGoal(0), isNotNull);
      expect(ProfileValidation.validateWeeklyGoal(-1), isNotNull);
      expect(ProfileValidation.validateWeeklyGoal(8), isNotNull);

      for (var i = 1; i <= 7; i++) {
        expect(ProfileValidation.validateWeeklyGoal(i), isNull);
        expect(ProfileValidation.isValidWeeklyGoal(i), isTrue);
      }
      expect(ProfileValidation.isValidWeeklyGoal(0), isFalse);
      expect(ProfileValidation.isValidWeeklyGoal(8), isFalse);
    });

    test('validates skillLevel, themeMode, and avatarId', () {
      expect(ProfileValidation.isValidSkillLevel('beginner'), isTrue);
      expect(ProfileValidation.isValidSkillLevel('intermediate'), isTrue);
      expect(ProfileValidation.isValidSkillLevel('advanced'), isTrue);
      expect(ProfileValidation.isValidSkillLevel('pro'), isFalse);

      expect(ProfileValidation.isValidThemeMode('system'), isTrue);
      expect(ProfileValidation.isValidThemeMode('light'), isTrue);
      expect(ProfileValidation.isValidThemeMode('dark'), isTrue);
      expect(ProfileValidation.isValidThemeMode('amoled'), isFalse);

      expect(ProfileValidation.avatarIds.length, 8);
      for (final id in ProfileValidation.avatarIds) {
        expect(ProfileValidation.isValidAvatarId(id), isTrue);
      }
      expect(ProfileValidation.isValidAvatarId('unknown'), isFalse);
    });
  });

  group('PlayerProfile model', () {
    test('supports JSON serialization round-trip and copyWith', () {
      final createdAt = DateTime.utc(2026, 1, 15, 10, 30);
      final original = PlayerProfile(
        userId: 'user-1',
        username: 'CourtPhantom',
        avatarId: 'blade',
        skillLevel: 'intermediate',
        position: 'PG',
        weeklyGoalSessions: 4,
        trainingGoals: const ['ball_handling', 'shooting'],
        themeMode: 'dark',
        createdAt: createdAt,
      );

      final roundTrip = PlayerProfile.fromJson(original.toJson());
      expect(roundTrip, equals(original));

      final cleared = original.copyWith(
        clearPosition: true,
        themeMode: 'light',
      );
      expect(cleared.position, isNull);
      expect(cleared.themeMode, 'light');
      expect(cleared.username, 'CourtPhantom');
    });
  });

  group('ProfileRepository implementations', () {
    test(
      'InMemoryProfileRepository saves, updates, exports, and resets',
      () async {
        final repo = InMemoryProfileRepository();
        expect(await repo.getProfile(), isNull);

        final profile = PlayerProfile(
          userId: 'u1',
          username: 'AceHooper',
          avatarId: 'hoop',
          skillLevel: 'beginner',
          weeklyGoalSessions: 3,
          createdAt: DateTime.utc(2026, 1, 1),
        );

        await repo.saveProfile(profile);
        expect((await repo.getProfile())?.username, 'AceHooper');

        await repo.updateThemeMode('dark');
        await repo.updateWeeklyGoal(5);
        final updated = await repo.getProfile();
        expect(updated?.themeMode, 'dark');
        expect(updated?.weeklyGoalSessions, 5);

        final exported =
            jsonDecode(
                  await repo.exportDataJson(additionalData: {'sessions': []}),
                )
                as Map<String, dynamic>;
        expect(exported['app'], 'BANKAI BASKETBALL');
        expect(
          (exported['profile'] as Map<String, dynamic>)['username'],
          'AceHooper',
        );
        expect(exported['sessions'], isEmpty);

        await repo.resetAllData();
        expect(await repo.getProfile(), isNull);
      },
    );

    test(
      'InMemoryProfileRepository rejects invalid username or goal',
      () async {
        final repo = InMemoryProfileRepository();
        final badProfile = PlayerProfile(
          userId: 'u1',
          username: 'ab',
          avatarId: 'hoop',
          skillLevel: 'beginner',
          weeklyGoalSessions: 3,
          createdAt: DateTime.utc(2026, 1, 1),
        );

        await expectLater(repo.saveProfile(badProfile), throwsArgumentError);
        await expectLater(repo.updateWeeklyGoal(8), throwsArgumentError);
        await expectLater(repo.updateThemeMode('invalid'), throwsArgumentError);
      },
    );

    test(
      'DriftProfileRepository delegates cleanly to storage backend',
      () async {
        final backend = _FakeStorageBackend();
        final repo = DriftProfileRepository(backend);

        final profile = PlayerProfile(
          userId: 'u2',
          username: 'DriftPlayer',
          avatarId: 'crown',
          skillLevel: 'advanced',
          position: 'SG',
          weeklyGoalSessions: 6,
          createdAt: DateTime.utc(2026, 2, 1),
        );

        await repo.saveProfile(profile);
        expect((await repo.getProfile())?.username, 'DriftPlayer');

        await repo.updateThemeMode('light');
        expect((await repo.getProfile())?.themeMode, 'light');

        await repo.updateWeeklyGoal(2);
        expect((await repo.getProfile())?.weeklyGoalSessions, 2);

        final exported =
            jsonDecode(await repo.exportDataJson()) as Map<String, dynamic>;
        expect(exported['sessions'], isList);

        await repo.resetAllData();
        expect(backend.cleared, isTrue);
        expect(await repo.getProfile(), isNull);
      },
    );
  });

  group('Riverpod profileProvider and themeModeProvider', () {
    test('manages profile lifecycle and themeMode reactivity', () async {
      final repo = InMemoryProfileRepository();
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      expect(await container.read(profileProvider.future), isNull);
      expect(container.read(themeModeProvider), ThemeMode.system);
      expect(container.read(hasCompletedOnboardingProvider), isFalse);

      await container
          .read(profileProvider.notifier)
          .createProfile(
            username: 'BankaiGuard',
            avatarId: 'flame',
            skillLevel: 'intermediate',
            position: 'PG',
            weeklyGoalSessions: 5,
            trainingGoals: const ['ball_handling', 'shooting'],
          );

      expect(container.read(hasCompletedOnboardingProvider), isTrue);
      expect(container.read(profileProvider).value?.username, 'BankaiGuard');

      await container.read(profileProvider.notifier).setThemeMode('dark');
      expect(container.read(themeModeProvider), ThemeMode.dark);

      await container.read(profileProvider.notifier).setThemeMode('light');
      expect(container.read(themeModeProvider), ThemeMode.light);

      await container.read(profileProvider.notifier).resetAllData();
      expect(container.read(profileProvider).value, isNull);
      expect(container.read(themeModeProvider), ThemeMode.system);
    });
  });
}

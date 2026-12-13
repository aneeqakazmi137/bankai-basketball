import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bankai_basketball/data/db/app_database.dart';
import 'package:bankai_basketball/data/repositories/drift_profile_storage_backend.dart';
import 'package:bankai_basketball/data/repositories/profile_repository.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';

void main() {
  test('onboarding answers survive a save and load round trip', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftProfileRepository(DriftProfileStorageBackend(db));

    await repo.saveProfile(
      PlayerProfile(
        userId: 'u1',
        username: 'Kai',
        avatarId: 'blade',
        skillLevel: 'intermediate',
        position: 'SG',
        weeklyGoalSessions: 4,
        trainingGoals: const ['shooting', 'ball_handling'],
        weaknesses: const ['inconsistent_shooting', 'slow_first_step'],
        focusCategories: const ['shooting_off_dribble', 'triple_threat'],
        createdAt: DateTime.utc(2026, 12, 13),
      ),
    );

    final loaded = await repo.getProfile();
    expect(loaded, isNotNull);
    expect(loaded!.username, 'Kai');
    expect(loaded.position, 'SG');
    expect(loaded.trainingGoals, ['shooting', 'ball_handling']);
    expect(loaded.weaknesses, ['inconsistent_shooting', 'slow_first_step']);
    expect(loaded.focusCategories, ['shooting_off_dribble', 'triple_threat']);
  });

  test('schema version 1 profiles upgrade without losing data', () async {
    final dir = Directory.systemTemp.createTempSync('bankai_migration_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/legacy.sqlite');

    final legacy = AppDatabase(
      NativeDatabase(
        file,
        setup: (raw) {
          raw.execute(
            'CREATE TABLE profile ('
            'id INTEGER NOT NULL DEFAULT 1, '
            'user_id TEXT NOT NULL, '
            'username TEXT NOT NULL, '
            'avatar_id TEXT NOT NULL, '
            'skill_level TEXT NOT NULL, '
            'position TEXT NULL, '
            'weekly_goal_sessions INTEGER NOT NULL DEFAULT 3, '
            'training_goals TEXT NOT NULL DEFAULT \'[]\', '
            'theme_mode TEXT NOT NULL DEFAULT \'system\', '
            'created_at INTEGER NOT NULL, '
            'PRIMARY KEY (id))',
          );
          raw.execute(
            'INSERT INTO profile (id, user_id, username, avatar_id, '
            'skill_level, weekly_goal_sessions, training_goals, theme_mode, '
            'created_at) VALUES (1, \'legacy_user\', \'OldHooper\', \'hoop\', '
            '\'beginner\', 3, \'["shooting"]\', \'system\', 1765660800)',
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    await legacy.customStatement('SELECT 1');
    await legacy.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final repo = DriftProfileRepository(DriftProfileStorageBackend(db));

    final loaded = await repo.getProfile();
    expect(loaded, isNotNull);
    expect(loaded!.username, 'OldHooper');
    expect(loaded.trainingGoals, ['shooting']);
    expect(loaded.weaknesses, isEmpty);
    expect(loaded.focusCategories, isEmpty);

    await repo.saveProfile(
      loaded.copyWith(
        weaknesses: const ['low_vertical'],
        focusCategories: const ['vertical_jump'],
      ),
    );

    final upgraded = await repo.getProfile();
    expect(upgraded!.weaknesses, ['low_vertical']);
    expect(upgraded.focusCategories, ['vertical_jump']);
    expect(await db.select(db.profiles).get(), hasLength(1));
  });
}

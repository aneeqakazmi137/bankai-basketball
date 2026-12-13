import 'package:drift/drift.dart';

/// Singleton player profile table (id = 1).
@DataClassName('ProfileRow')
class Profiles extends Table {
  @override
  String get tableName => 'profile';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get userId => text()();
  TextColumn get username => text()();
  TextColumn get avatarId => text()();
  TextColumn get skillLevel => text()();
  TextColumn get position => text().nullable()();
  IntColumn get weeklyGoalSessions =>
      integer().withDefault(const Constant(3))();
  TextColumn get trainingGoals => text().withDefault(const Constant('[]'))();
  TextColumn get weaknesses => text().withDefault(const Constant('[]'))();
  TextColumn get focusCategories => text().withDefault(const Constant('[]'))();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Persisted workout session records.
@DataClassName('WorkoutSessionRow')
@TableIndex(name: 'idx_workout_sessions_local_date', columns: {#localDate})
@TableIndex(name: 'idx_workout_sessions_category', columns: {#primaryCategory})
@TableIndex(name: 'idx_workout_sessions_started_at', columns: {#startedAt})
class WorkoutSessions extends Table {
  @override
  String get tableName => 'workout_sessions';

  TextColumn get id => text()();
  TextColumn get workoutId => text()();
  TextColumn get workoutNameSnapshot => text()();
  TextColumn get source => text()();
  TextColumn get primaryCategory => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get localDate => text()();
  TextColumn get status => text()();
  IntColumn get activeSeconds => integer().withDefault(const Constant(0))();
  IntColumn get drillsPlanned => integer().withDefault(const Constant(0))();
  IntColumn get drillsCompleted => integer().withDefault(const Constant(0))();
  IntColumn get drillsSkipped => integer().withDefault(const Constant(0))();
  IntColumn get xpEarned => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Per-drill execution results belonging to a workout session.
@DataClassName('SessionDrillResultRow')
@TableIndex(name: 'idx_session_drill_results_session_id', columns: {#sessionId})
@TableIndex(name: 'idx_session_drill_results_drill_id', columns: {#drillId})
@TableIndex(name: 'idx_session_drill_results_category', columns: {#category})
class SessionDrillResults extends Table {
  @override
  String get tableName => 'session_drill_results';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId =>
      text().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer()();
  TextColumn get drillId => text()();
  TextColumn get drillNameSnapshot => text()();
  TextColumn get category => text()();
  TextColumn get status => text()();
  IntColumn get plannedSets => integer()();
  IntColumn get plannedReps => integer().nullable()();
  IntColumn get plannedDurationSeconds => integer().nullable()();
  IntColumn get actualSets => integer().withDefault(const Constant(0))();
  IntColumn get actualRepsTotal => integer().withDefault(const Constant(0))();
  IntColumn get attemptsTotal => integer().nullable()();
  IntColumn get activeSeconds => integer().withDefault(const Constant(0))();
  BoolColumn get modified => boolean().withDefault(const Constant(false))();
  IntColumn get xpEarned => integer().withDefault(const Constant(0))();
}

/// Ledger of all XP awards (workout, challenge, achievement).
@DataClassName('XpEventRow')
@TableIndex(name: 'idx_xp_events_local_date', columns: {#localDate})
@TableIndex(name: 'idx_xp_events_source', columns: {#source})
class XpEvents extends Table {
  @override
  String get tableName => 'xp_events';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text()();
  TextColumn get sourceRef => text()();
  IntColumn get amount => integer()();
  TextColumn get localDate => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Scheduled daily and weekly challenge instances.
@DataClassName('ChallengeInstanceRow')
@TableIndex(name: 'idx_challenge_instances_period_key', columns: {#periodKey})
@TableIndex(
  name: 'idx_challenge_instances_completed_at',
  columns: {#completedAt},
)
class ChallengeInstances extends Table {
  @override
  String get tableName => 'challenge_instances';

  TextColumn get id => text()();
  TextColumn get templateId => text()();
  TextColumn get period => text()();
  TextColumn get periodKey => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  TextColumn get metric => text()();
  TextColumn get category => text().nullable()();
  IntColumn get target => integer()();
  IntColumn get rewardXp => integer()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {templateId, periodKey},
  ];
}

/// Unlocked achievement records.
@DataClassName('AchievementUnlockRow')
class AchievementUnlocks extends Table {
  @override
  String get tableName => 'achievement_unlocks';

  TextColumn get achievementId => text()();
  DateTimeColumn get unlockedAt => dateTime()();
  TextColumn get sessionId => text().nullable()();

  @override
  Set<Column> get primaryKey => {achievementId};
}

/// User-created custom workouts.
@DataClassName('CustomWorkoutRow')
class CustomWorkouts extends Table {
  @override
  String get tableName => 'custom_workouts';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get primaryCategory => text()();
  TextColumn get difficulty =>
      text().withDefault(const Constant('intermediate'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Ordered drill items inside a custom workout.
@DataClassName('CustomWorkoutItemRow')
@TableIndex(
  name: 'idx_custom_workout_items_workout_id',
  columns: {#customWorkoutId},
)
class CustomWorkoutItems extends Table {
  @override
  String get tableName => 'custom_workout_items';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get customWorkoutId =>
      text().references(CustomWorkouts, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer()();
  TextColumn get drillId => text()();
  IntColumn get sets => integer()();
  IntColumn get reps => integer().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get restAfterSeconds => integer().withDefault(const Constant(45))();
  IntColumn get restBetweenSetsSeconds =>
      integer().withDefault(const Constant(30))();
}

/// Singleton active/interrupted workout session snapshot (id = 1).
@DataClassName('ActiveSessionRow')
class ActiveSessions extends Table {
  @override
  String get tableName => 'active_session';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get snapshotJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

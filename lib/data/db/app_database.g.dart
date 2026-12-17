// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarIdMeta = const VerificationMeta(
    'avatarId',
  );
  @override
  late final GeneratedColumn<String> avatarId = GeneratedColumn<String>(
    'avatar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillLevelMeta = const VerificationMeta(
    'skillLevel',
  );
  @override
  late final GeneratedColumn<String> skillLevel = GeneratedColumn<String>(
    'skill_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyGoalSessionsMeta =
      const VerificationMeta('weeklyGoalSessions');
  @override
  late final GeneratedColumn<int> weeklyGoalSessions = GeneratedColumn<int>(
    'weekly_goal_sessions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _trainingGoalsMeta = const VerificationMeta(
    'trainingGoals',
  );
  @override
  late final GeneratedColumn<String> trainingGoals = GeneratedColumn<String>(
    'training_goals',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _weaknessesMeta = const VerificationMeta(
    'weaknesses',
  );
  @override
  late final GeneratedColumn<String> weaknesses = GeneratedColumn<String>(
    'weaknesses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _focusCategoriesMeta = const VerificationMeta(
    'focusCategories',
  );
  @override
  late final GeneratedColumn<String> focusCategories = GeneratedColumn<String>(
    'focus_categories',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    username,
    avatarId,
    skillLevel,
    position,
    weeklyGoalSessions,
    trainingGoals,
    weaknesses,
    focusCategories,
    themeMode,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('avatar_id')) {
      context.handle(
        _avatarIdMeta,
        avatarId.isAcceptableOrUnknown(data['avatar_id']!, _avatarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarIdMeta);
    }
    if (data.containsKey('skill_level')) {
      context.handle(
        _skillLevelMeta,
        skillLevel.isAcceptableOrUnknown(data['skill_level']!, _skillLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_skillLevelMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('weekly_goal_sessions')) {
      context.handle(
        _weeklyGoalSessionsMeta,
        weeklyGoalSessions.isAcceptableOrUnknown(
          data['weekly_goal_sessions']!,
          _weeklyGoalSessionsMeta,
        ),
      );
    }
    if (data.containsKey('training_goals')) {
      context.handle(
        _trainingGoalsMeta,
        trainingGoals.isAcceptableOrUnknown(
          data['training_goals']!,
          _trainingGoalsMeta,
        ),
      );
    }
    if (data.containsKey('weaknesses')) {
      context.handle(
        _weaknessesMeta,
        weaknesses.isAcceptableOrUnknown(data['weaknesses']!, _weaknessesMeta),
      );
    }
    if (data.containsKey('focus_categories')) {
      context.handle(
        _focusCategoriesMeta,
        focusCategories.isAcceptableOrUnknown(
          data['focus_categories']!,
          _focusCategoriesMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      avatarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_id'],
      )!,
      skillLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_level'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position'],
      ),
      weeklyGoalSessions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_goal_sessions'],
      )!,
      trainingGoals: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}training_goals'],
      )!,
      weaknesses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weaknesses'],
      )!,
      focusCategories: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_categories'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final String userId;
  final String username;
  final String avatarId;
  final String skillLevel;
  final String? position;
  final int weeklyGoalSessions;
  final String trainingGoals;
  final String weaknesses;
  final String focusCategories;
  final String themeMode;
  final DateTime createdAt;
  const ProfileRow({
    required this.id,
    required this.userId,
    required this.username,
    required this.avatarId,
    required this.skillLevel,
    this.position,
    required this.weeklyGoalSessions,
    required this.trainingGoals,
    required this.weaknesses,
    required this.focusCategories,
    required this.themeMode,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['username'] = Variable<String>(username);
    map['avatar_id'] = Variable<String>(avatarId);
    map['skill_level'] = Variable<String>(skillLevel);
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<String>(position);
    }
    map['weekly_goal_sessions'] = Variable<int>(weeklyGoalSessions);
    map['training_goals'] = Variable<String>(trainingGoals);
    map['weaknesses'] = Variable<String>(weaknesses);
    map['focus_categories'] = Variable<String>(focusCategories);
    map['theme_mode'] = Variable<String>(themeMode);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      userId: Value(userId),
      username: Value(username),
      avatarId: Value(avatarId),
      skillLevel: Value(skillLevel),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
      weeklyGoalSessions: Value(weeklyGoalSessions),
      trainingGoals: Value(trainingGoals),
      weaknesses: Value(weaknesses),
      focusCategories: Value(focusCategories),
      themeMode: Value(themeMode),
      createdAt: Value(createdAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      username: serializer.fromJson<String>(json['username']),
      avatarId: serializer.fromJson<String>(json['avatarId']),
      skillLevel: serializer.fromJson<String>(json['skillLevel']),
      position: serializer.fromJson<String?>(json['position']),
      weeklyGoalSessions: serializer.fromJson<int>(json['weeklyGoalSessions']),
      trainingGoals: serializer.fromJson<String>(json['trainingGoals']),
      weaknesses: serializer.fromJson<String>(json['weaknesses']),
      focusCategories: serializer.fromJson<String>(json['focusCategories']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'username': serializer.toJson<String>(username),
      'avatarId': serializer.toJson<String>(avatarId),
      'skillLevel': serializer.toJson<String>(skillLevel),
      'position': serializer.toJson<String?>(position),
      'weeklyGoalSessions': serializer.toJson<int>(weeklyGoalSessions),
      'trainingGoals': serializer.toJson<String>(trainingGoals),
      'weaknesses': serializer.toJson<String>(weaknesses),
      'focusCategories': serializer.toJson<String>(focusCategories),
      'themeMode': serializer.toJson<String>(themeMode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ProfileRow copyWith({
    int? id,
    String? userId,
    String? username,
    String? avatarId,
    String? skillLevel,
    Value<String?> position = const Value.absent(),
    int? weeklyGoalSessions,
    String? trainingGoals,
    String? weaknesses,
    String? focusCategories,
    String? themeMode,
    DateTime? createdAt,
  }) => ProfileRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    username: username ?? this.username,
    avatarId: avatarId ?? this.avatarId,
    skillLevel: skillLevel ?? this.skillLevel,
    position: position.present ? position.value : this.position,
    weeklyGoalSessions: weeklyGoalSessions ?? this.weeklyGoalSessions,
    trainingGoals: trainingGoals ?? this.trainingGoals,
    weaknesses: weaknesses ?? this.weaknesses,
    focusCategories: focusCategories ?? this.focusCategories,
    themeMode: themeMode ?? this.themeMode,
    createdAt: createdAt ?? this.createdAt,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      username: data.username.present ? data.username.value : this.username,
      avatarId: data.avatarId.present ? data.avatarId.value : this.avatarId,
      skillLevel: data.skillLevel.present
          ? data.skillLevel.value
          : this.skillLevel,
      position: data.position.present ? data.position.value : this.position,
      weeklyGoalSessions: data.weeklyGoalSessions.present
          ? data.weeklyGoalSessions.value
          : this.weeklyGoalSessions,
      trainingGoals: data.trainingGoals.present
          ? data.trainingGoals.value
          : this.trainingGoals,
      weaknesses: data.weaknesses.present
          ? data.weaknesses.value
          : this.weaknesses,
      focusCategories: data.focusCategories.present
          ? data.focusCategories.value
          : this.focusCategories,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('username: $username, ')
          ..write('avatarId: $avatarId, ')
          ..write('skillLevel: $skillLevel, ')
          ..write('position: $position, ')
          ..write('weeklyGoalSessions: $weeklyGoalSessions, ')
          ..write('trainingGoals: $trainingGoals, ')
          ..write('weaknesses: $weaknesses, ')
          ..write('focusCategories: $focusCategories, ')
          ..write('themeMode: $themeMode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    username,
    avatarId,
    skillLevel,
    position,
    weeklyGoalSessions,
    trainingGoals,
    weaknesses,
    focusCategories,
    themeMode,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.username == this.username &&
          other.avatarId == this.avatarId &&
          other.skillLevel == this.skillLevel &&
          other.position == this.position &&
          other.weeklyGoalSessions == this.weeklyGoalSessions &&
          other.trainingGoals == this.trainingGoals &&
          other.weaknesses == this.weaknesses &&
          other.focusCategories == this.focusCategories &&
          other.themeMode == this.themeMode &&
          other.createdAt == this.createdAt);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> username;
  final Value<String> avatarId;
  final Value<String> skillLevel;
  final Value<String?> position;
  final Value<int> weeklyGoalSessions;
  final Value<String> trainingGoals;
  final Value<String> weaknesses;
  final Value<String> focusCategories;
  final Value<String> themeMode;
  final Value<DateTime> createdAt;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.username = const Value.absent(),
    this.avatarId = const Value.absent(),
    this.skillLevel = const Value.absent(),
    this.position = const Value.absent(),
    this.weeklyGoalSessions = const Value.absent(),
    this.trainingGoals = const Value.absent(),
    this.weaknesses = const Value.absent(),
    this.focusCategories = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String username,
    required String avatarId,
    required String skillLevel,
    this.position = const Value.absent(),
    this.weeklyGoalSessions = const Value.absent(),
    this.trainingGoals = const Value.absent(),
    this.weaknesses = const Value.absent(),
    this.focusCategories = const Value.absent(),
    this.themeMode = const Value.absent(),
    required DateTime createdAt,
  }) : userId = Value(userId),
       username = Value(username),
       avatarId = Value(avatarId),
       skillLevel = Value(skillLevel),
       createdAt = Value(createdAt);
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? username,
    Expression<String>? avatarId,
    Expression<String>? skillLevel,
    Expression<String>? position,
    Expression<int>? weeklyGoalSessions,
    Expression<String>? trainingGoals,
    Expression<String>? weaknesses,
    Expression<String>? focusCategories,
    Expression<String>? themeMode,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (username != null) 'username': username,
      if (avatarId != null) 'avatar_id': avatarId,
      if (skillLevel != null) 'skill_level': skillLevel,
      if (position != null) 'position': position,
      if (weeklyGoalSessions != null)
        'weekly_goal_sessions': weeklyGoalSessions,
      if (trainingGoals != null) 'training_goals': trainingGoals,
      if (weaknesses != null) 'weaknesses': weaknesses,
      if (focusCategories != null) 'focus_categories': focusCategories,
      if (themeMode != null) 'theme_mode': themeMode,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<String>? username,
    Value<String>? avatarId,
    Value<String>? skillLevel,
    Value<String?>? position,
    Value<int>? weeklyGoalSessions,
    Value<String>? trainingGoals,
    Value<String>? weaknesses,
    Value<String>? focusCategories,
    Value<String>? themeMode,
    Value<DateTime>? createdAt,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      avatarId: avatarId ?? this.avatarId,
      skillLevel: skillLevel ?? this.skillLevel,
      position: position ?? this.position,
      weeklyGoalSessions: weeklyGoalSessions ?? this.weeklyGoalSessions,
      trainingGoals: trainingGoals ?? this.trainingGoals,
      weaknesses: weaknesses ?? this.weaknesses,
      focusCategories: focusCategories ?? this.focusCategories,
      themeMode: themeMode ?? this.themeMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (avatarId.present) {
      map['avatar_id'] = Variable<String>(avatarId.value);
    }
    if (skillLevel.present) {
      map['skill_level'] = Variable<String>(skillLevel.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (weeklyGoalSessions.present) {
      map['weekly_goal_sessions'] = Variable<int>(weeklyGoalSessions.value);
    }
    if (trainingGoals.present) {
      map['training_goals'] = Variable<String>(trainingGoals.value);
    }
    if (weaknesses.present) {
      map['weaknesses'] = Variable<String>(weaknesses.value);
    }
    if (focusCategories.present) {
      map['focus_categories'] = Variable<String>(focusCategories.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('username: $username, ')
          ..write('avatarId: $avatarId, ')
          ..write('skillLevel: $skillLevel, ')
          ..write('position: $position, ')
          ..write('weeklyGoalSessions: $weeklyGoalSessions, ')
          ..write('trainingGoals: $trainingGoals, ')
          ..write('weaknesses: $weaknesses, ')
          ..write('focusCategories: $focusCategories, ')
          ..write('themeMode: $themeMode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutNameSnapshotMeta =
      const VerificationMeta('workoutNameSnapshot');
  @override
  late final GeneratedColumn<String> workoutNameSnapshot =
      GeneratedColumn<String>(
        'workout_name_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryCategoryMeta = const VerificationMeta(
    'primaryCategory',
  );
  @override
  late final GeneratedColumn<String> primaryCategory = GeneratedColumn<String>(
    'primary_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeSecondsMeta = const VerificationMeta(
    'activeSeconds',
  );
  @override
  late final GeneratedColumn<int> activeSeconds = GeneratedColumn<int>(
    'active_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _drillsPlannedMeta = const VerificationMeta(
    'drillsPlanned',
  );
  @override
  late final GeneratedColumn<int> drillsPlanned = GeneratedColumn<int>(
    'drills_planned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _drillsCompletedMeta = const VerificationMeta(
    'drillsCompleted',
  );
  @override
  late final GeneratedColumn<int> drillsCompleted = GeneratedColumn<int>(
    'drills_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _drillsSkippedMeta = const VerificationMeta(
    'drillsSkipped',
  );
  @override
  late final GeneratedColumn<int> drillsSkipped = GeneratedColumn<int>(
    'drills_skipped',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _xpEarnedMeta = const VerificationMeta(
    'xpEarned',
  );
  @override
  late final GeneratedColumn<int> xpEarned = GeneratedColumn<int>(
    'xp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutId,
    workoutNameSnapshot,
    source,
    primaryCategory,
    startedAt,
    endedAt,
    localDate,
    status,
    activeSeconds,
    drillsPlanned,
    drillsCompleted,
    drillsSkipped,
    xpEarned,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('workout_name_snapshot')) {
      context.handle(
        _workoutNameSnapshotMeta,
        workoutNameSnapshot.isAcceptableOrUnknown(
          data['workout_name_snapshot']!,
          _workoutNameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutNameSnapshotMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('primary_category')) {
      context.handle(
        _primaryCategoryMeta,
        primaryCategory.isAcceptableOrUnknown(
          data['primary_category']!,
          _primaryCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryCategoryMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('active_seconds')) {
      context.handle(
        _activeSecondsMeta,
        activeSeconds.isAcceptableOrUnknown(
          data['active_seconds']!,
          _activeSecondsMeta,
        ),
      );
    }
    if (data.containsKey('drills_planned')) {
      context.handle(
        _drillsPlannedMeta,
        drillsPlanned.isAcceptableOrUnknown(
          data['drills_planned']!,
          _drillsPlannedMeta,
        ),
      );
    }
    if (data.containsKey('drills_completed')) {
      context.handle(
        _drillsCompletedMeta,
        drillsCompleted.isAcceptableOrUnknown(
          data['drills_completed']!,
          _drillsCompletedMeta,
        ),
      );
    }
    if (data.containsKey('drills_skipped')) {
      context.handle(
        _drillsSkippedMeta,
        drillsSkipped.isAcceptableOrUnknown(
          data['drills_skipped']!,
          _drillsSkippedMeta,
        ),
      );
    }
    if (data.containsKey('xp_earned')) {
      context.handle(
        _xpEarnedMeta,
        xpEarned.isAcceptableOrUnknown(data['xp_earned']!, _xpEarnedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      workoutNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_name_snapshot'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      primaryCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_category'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      activeSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_seconds'],
      )!,
      drillsPlanned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drills_planned'],
      )!,
      drillsCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drills_completed'],
      )!,
      drillsSkipped: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drills_skipped'],
      )!,
      xpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_earned'],
      )!,
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSessionRow extends DataClass
    implements Insertable<WorkoutSessionRow> {
  final String id;
  final String workoutId;
  final String workoutNameSnapshot;
  final String source;
  final String primaryCategory;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String localDate;
  final String status;
  final int activeSeconds;
  final int drillsPlanned;
  final int drillsCompleted;
  final int drillsSkipped;
  final int xpEarned;
  const WorkoutSessionRow({
    required this.id,
    required this.workoutId,
    required this.workoutNameSnapshot,
    required this.source,
    required this.primaryCategory,
    required this.startedAt,
    this.endedAt,
    required this.localDate,
    required this.status,
    required this.activeSeconds,
    required this.drillsPlanned,
    required this.drillsCompleted,
    required this.drillsSkipped,
    required this.xpEarned,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workout_id'] = Variable<String>(workoutId);
    map['workout_name_snapshot'] = Variable<String>(workoutNameSnapshot);
    map['source'] = Variable<String>(source);
    map['primary_category'] = Variable<String>(primaryCategory);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['local_date'] = Variable<String>(localDate);
    map['status'] = Variable<String>(status);
    map['active_seconds'] = Variable<int>(activeSeconds);
    map['drills_planned'] = Variable<int>(drillsPlanned);
    map['drills_completed'] = Variable<int>(drillsCompleted);
    map['drills_skipped'] = Variable<int>(drillsSkipped);
    map['xp_earned'] = Variable<int>(xpEarned);
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      workoutNameSnapshot: Value(workoutNameSnapshot),
      source: Value(source),
      primaryCategory: Value(primaryCategory),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      localDate: Value(localDate),
      status: Value(status),
      activeSeconds: Value(activeSeconds),
      drillsPlanned: Value(drillsPlanned),
      drillsCompleted: Value(drillsCompleted),
      drillsSkipped: Value(drillsSkipped),
      xpEarned: Value(xpEarned),
    );
  }

  factory WorkoutSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionRow(
      id: serializer.fromJson<String>(json['id']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      workoutNameSnapshot: serializer.fromJson<String>(
        json['workoutNameSnapshot'],
      ),
      source: serializer.fromJson<String>(json['source']),
      primaryCategory: serializer.fromJson<String>(json['primaryCategory']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      localDate: serializer.fromJson<String>(json['localDate']),
      status: serializer.fromJson<String>(json['status']),
      activeSeconds: serializer.fromJson<int>(json['activeSeconds']),
      drillsPlanned: serializer.fromJson<int>(json['drillsPlanned']),
      drillsCompleted: serializer.fromJson<int>(json['drillsCompleted']),
      drillsSkipped: serializer.fromJson<int>(json['drillsSkipped']),
      xpEarned: serializer.fromJson<int>(json['xpEarned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workoutId': serializer.toJson<String>(workoutId),
      'workoutNameSnapshot': serializer.toJson<String>(workoutNameSnapshot),
      'source': serializer.toJson<String>(source),
      'primaryCategory': serializer.toJson<String>(primaryCategory),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'localDate': serializer.toJson<String>(localDate),
      'status': serializer.toJson<String>(status),
      'activeSeconds': serializer.toJson<int>(activeSeconds),
      'drillsPlanned': serializer.toJson<int>(drillsPlanned),
      'drillsCompleted': serializer.toJson<int>(drillsCompleted),
      'drillsSkipped': serializer.toJson<int>(drillsSkipped),
      'xpEarned': serializer.toJson<int>(xpEarned),
    };
  }

  WorkoutSessionRow copyWith({
    String? id,
    String? workoutId,
    String? workoutNameSnapshot,
    String? source,
    String? primaryCategory,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    String? localDate,
    String? status,
    int? activeSeconds,
    int? drillsPlanned,
    int? drillsCompleted,
    int? drillsSkipped,
    int? xpEarned,
  }) => WorkoutSessionRow(
    id: id ?? this.id,
    workoutId: workoutId ?? this.workoutId,
    workoutNameSnapshot: workoutNameSnapshot ?? this.workoutNameSnapshot,
    source: source ?? this.source,
    primaryCategory: primaryCategory ?? this.primaryCategory,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    localDate: localDate ?? this.localDate,
    status: status ?? this.status,
    activeSeconds: activeSeconds ?? this.activeSeconds,
    drillsPlanned: drillsPlanned ?? this.drillsPlanned,
    drillsCompleted: drillsCompleted ?? this.drillsCompleted,
    drillsSkipped: drillsSkipped ?? this.drillsSkipped,
    xpEarned: xpEarned ?? this.xpEarned,
  );
  WorkoutSessionRow copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSessionRow(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      workoutNameSnapshot: data.workoutNameSnapshot.present
          ? data.workoutNameSnapshot.value
          : this.workoutNameSnapshot,
      source: data.source.present ? data.source.value : this.source,
      primaryCategory: data.primaryCategory.present
          ? data.primaryCategory.value
          : this.primaryCategory,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      status: data.status.present ? data.status.value : this.status,
      activeSeconds: data.activeSeconds.present
          ? data.activeSeconds.value
          : this.activeSeconds,
      drillsPlanned: data.drillsPlanned.present
          ? data.drillsPlanned.value
          : this.drillsPlanned,
      drillsCompleted: data.drillsCompleted.present
          ? data.drillsCompleted.value
          : this.drillsCompleted,
      drillsSkipped: data.drillsSkipped.present
          ? data.drillsSkipped.value
          : this.drillsSkipped,
      xpEarned: data.xpEarned.present ? data.xpEarned.value : this.xpEarned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionRow(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('workoutNameSnapshot: $workoutNameSnapshot, ')
          ..write('source: $source, ')
          ..write('primaryCategory: $primaryCategory, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('localDate: $localDate, ')
          ..write('status: $status, ')
          ..write('activeSeconds: $activeSeconds, ')
          ..write('drillsPlanned: $drillsPlanned, ')
          ..write('drillsCompleted: $drillsCompleted, ')
          ..write('drillsSkipped: $drillsSkipped, ')
          ..write('xpEarned: $xpEarned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutId,
    workoutNameSnapshot,
    source,
    primaryCategory,
    startedAt,
    endedAt,
    localDate,
    status,
    activeSeconds,
    drillsPlanned,
    drillsCompleted,
    drillsSkipped,
    xpEarned,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionRow &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.workoutNameSnapshot == this.workoutNameSnapshot &&
          other.source == this.source &&
          other.primaryCategory == this.primaryCategory &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.localDate == this.localDate &&
          other.status == this.status &&
          other.activeSeconds == this.activeSeconds &&
          other.drillsPlanned == this.drillsPlanned &&
          other.drillsCompleted == this.drillsCompleted &&
          other.drillsSkipped == this.drillsSkipped &&
          other.xpEarned == this.xpEarned);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSessionRow> {
  final Value<String> id;
  final Value<String> workoutId;
  final Value<String> workoutNameSnapshot;
  final Value<String> source;
  final Value<String> primaryCategory;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String> localDate;
  final Value<String> status;
  final Value<int> activeSeconds;
  final Value<int> drillsPlanned;
  final Value<int> drillsCompleted;
  final Value<int> drillsSkipped;
  final Value<int> xpEarned;
  final Value<int> rowid;
  const WorkoutSessionsCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.workoutNameSnapshot = const Value.absent(),
    this.source = const Value.absent(),
    this.primaryCategory = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.status = const Value.absent(),
    this.activeSeconds = const Value.absent(),
    this.drillsPlanned = const Value.absent(),
    this.drillsCompleted = const Value.absent(),
    this.drillsSkipped = const Value.absent(),
    this.xpEarned = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    required String id,
    required String workoutId,
    required String workoutNameSnapshot,
    required String source,
    required String primaryCategory,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required String localDate,
    required String status,
    this.activeSeconds = const Value.absent(),
    this.drillsPlanned = const Value.absent(),
    this.drillsCompleted = const Value.absent(),
    this.drillsSkipped = const Value.absent(),
    this.xpEarned = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workoutId = Value(workoutId),
       workoutNameSnapshot = Value(workoutNameSnapshot),
       source = Value(source),
       primaryCategory = Value(primaryCategory),
       startedAt = Value(startedAt),
       localDate = Value(localDate),
       status = Value(status);
  static Insertable<WorkoutSessionRow> custom({
    Expression<String>? id,
    Expression<String>? workoutId,
    Expression<String>? workoutNameSnapshot,
    Expression<String>? source,
    Expression<String>? primaryCategory,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? localDate,
    Expression<String>? status,
    Expression<int>? activeSeconds,
    Expression<int>? drillsPlanned,
    Expression<int>? drillsCompleted,
    Expression<int>? drillsSkipped,
    Expression<int>? xpEarned,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (workoutNameSnapshot != null)
        'workout_name_snapshot': workoutNameSnapshot,
      if (source != null) 'source': source,
      if (primaryCategory != null) 'primary_category': primaryCategory,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (localDate != null) 'local_date': localDate,
      if (status != null) 'status': status,
      if (activeSeconds != null) 'active_seconds': activeSeconds,
      if (drillsPlanned != null) 'drills_planned': drillsPlanned,
      if (drillsCompleted != null) 'drills_completed': drillsCompleted,
      if (drillsSkipped != null) 'drills_skipped': drillsSkipped,
      if (xpEarned != null) 'xp_earned': xpEarned,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? workoutId,
    Value<String>? workoutNameSnapshot,
    Value<String>? source,
    Value<String>? primaryCategory,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String>? localDate,
    Value<String>? status,
    Value<int>? activeSeconds,
    Value<int>? drillsPlanned,
    Value<int>? drillsCompleted,
    Value<int>? drillsSkipped,
    Value<int>? xpEarned,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      workoutNameSnapshot: workoutNameSnapshot ?? this.workoutNameSnapshot,
      source: source ?? this.source,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      localDate: localDate ?? this.localDate,
      status: status ?? this.status,
      activeSeconds: activeSeconds ?? this.activeSeconds,
      drillsPlanned: drillsPlanned ?? this.drillsPlanned,
      drillsCompleted: drillsCompleted ?? this.drillsCompleted,
      drillsSkipped: drillsSkipped ?? this.drillsSkipped,
      xpEarned: xpEarned ?? this.xpEarned,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (workoutNameSnapshot.present) {
      map['workout_name_snapshot'] = Variable<String>(
        workoutNameSnapshot.value,
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (primaryCategory.present) {
      map['primary_category'] = Variable<String>(primaryCategory.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (activeSeconds.present) {
      map['active_seconds'] = Variable<int>(activeSeconds.value);
    }
    if (drillsPlanned.present) {
      map['drills_planned'] = Variable<int>(drillsPlanned.value);
    }
    if (drillsCompleted.present) {
      map['drills_completed'] = Variable<int>(drillsCompleted.value);
    }
    if (drillsSkipped.present) {
      map['drills_skipped'] = Variable<int>(drillsSkipped.value);
    }
    if (xpEarned.present) {
      map['xp_earned'] = Variable<int>(xpEarned.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('workoutNameSnapshot: $workoutNameSnapshot, ')
          ..write('source: $source, ')
          ..write('primaryCategory: $primaryCategory, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('localDate: $localDate, ')
          ..write('status: $status, ')
          ..write('activeSeconds: $activeSeconds, ')
          ..write('drillsPlanned: $drillsPlanned, ')
          ..write('drillsCompleted: $drillsCompleted, ')
          ..write('drillsSkipped: $drillsSkipped, ')
          ..write('xpEarned: $xpEarned, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionDrillResultsTable extends SessionDrillResults
    with TableInfo<$SessionDrillResultsTable, SessionDrillResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionDrillResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drillIdMeta = const VerificationMeta(
    'drillId',
  );
  @override
  late final GeneratedColumn<String> drillId = GeneratedColumn<String>(
    'drill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drillNameSnapshotMeta = const VerificationMeta(
    'drillNameSnapshot',
  );
  @override
  late final GeneratedColumn<String> drillNameSnapshot =
      GeneratedColumn<String>(
        'drill_name_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedSetsMeta = const VerificationMeta(
    'plannedSets',
  );
  @override
  late final GeneratedColumn<int> plannedSets = GeneratedColumn<int>(
    'planned_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedRepsMeta = const VerificationMeta(
    'plannedReps',
  );
  @override
  late final GeneratedColumn<int> plannedReps = GeneratedColumn<int>(
    'planned_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedDurationSecondsMeta =
      const VerificationMeta('plannedDurationSeconds');
  @override
  late final GeneratedColumn<int> plannedDurationSeconds = GeneratedColumn<int>(
    'planned_duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualSetsMeta = const VerificationMeta(
    'actualSets',
  );
  @override
  late final GeneratedColumn<int> actualSets = GeneratedColumn<int>(
    'actual_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualRepsTotalMeta = const VerificationMeta(
    'actualRepsTotal',
  );
  @override
  late final GeneratedColumn<int> actualRepsTotal = GeneratedColumn<int>(
    'actual_reps_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsTotalMeta = const VerificationMeta(
    'attemptsTotal',
  );
  @override
  late final GeneratedColumn<int> attemptsTotal = GeneratedColumn<int>(
    'attempts_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeSecondsMeta = const VerificationMeta(
    'activeSeconds',
  );
  @override
  late final GeneratedColumn<int> activeSeconds = GeneratedColumn<int>(
    'active_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<bool> modified = GeneratedColumn<bool>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("modified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _xpEarnedMeta = const VerificationMeta(
    'xpEarned',
  );
  @override
  late final GeneratedColumn<int> xpEarned = GeneratedColumn<int>(
    'xp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    orderIndex,
    drillId,
    drillNameSnapshot,
    category,
    status,
    plannedSets,
    plannedReps,
    plannedDurationSeconds,
    actualSets,
    actualRepsTotal,
    attemptsTotal,
    activeSeconds,
    modified,
    xpEarned,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_drill_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionDrillResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('drill_id')) {
      context.handle(
        _drillIdMeta,
        drillId.isAcceptableOrUnknown(data['drill_id']!, _drillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drillIdMeta);
    }
    if (data.containsKey('drill_name_snapshot')) {
      context.handle(
        _drillNameSnapshotMeta,
        drillNameSnapshot.isAcceptableOrUnknown(
          data['drill_name_snapshot']!,
          _drillNameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_drillNameSnapshotMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('planned_sets')) {
      context.handle(
        _plannedSetsMeta,
        plannedSets.isAcceptableOrUnknown(
          data['planned_sets']!,
          _plannedSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedSetsMeta);
    }
    if (data.containsKey('planned_reps')) {
      context.handle(
        _plannedRepsMeta,
        plannedReps.isAcceptableOrUnknown(
          data['planned_reps']!,
          _plannedRepsMeta,
        ),
      );
    }
    if (data.containsKey('planned_duration_seconds')) {
      context.handle(
        _plannedDurationSecondsMeta,
        plannedDurationSeconds.isAcceptableOrUnknown(
          data['planned_duration_seconds']!,
          _plannedDurationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('actual_sets')) {
      context.handle(
        _actualSetsMeta,
        actualSets.isAcceptableOrUnknown(data['actual_sets']!, _actualSetsMeta),
      );
    }
    if (data.containsKey('actual_reps_total')) {
      context.handle(
        _actualRepsTotalMeta,
        actualRepsTotal.isAcceptableOrUnknown(
          data['actual_reps_total']!,
          _actualRepsTotalMeta,
        ),
      );
    }
    if (data.containsKey('attempts_total')) {
      context.handle(
        _attemptsTotalMeta,
        attemptsTotal.isAcceptableOrUnknown(
          data['attempts_total']!,
          _attemptsTotalMeta,
        ),
      );
    }
    if (data.containsKey('active_seconds')) {
      context.handle(
        _activeSecondsMeta,
        activeSeconds.isAcceptableOrUnknown(
          data['active_seconds']!,
          _activeSecondsMeta,
        ),
      );
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    }
    if (data.containsKey('xp_earned')) {
      context.handle(
        _xpEarnedMeta,
        xpEarned.isAcceptableOrUnknown(data['xp_earned']!, _xpEarnedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionDrillResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionDrillResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      drillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drill_id'],
      )!,
      drillNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drill_name_snapshot'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      plannedSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_sets'],
      )!,
      plannedReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_reps'],
      ),
      plannedDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_duration_seconds'],
      ),
      actualSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_sets'],
      )!,
      actualRepsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_reps_total'],
      )!,
      attemptsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts_total'],
      ),
      activeSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_seconds'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}modified'],
      )!,
      xpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_earned'],
      )!,
    );
  }

  @override
  $SessionDrillResultsTable createAlias(String alias) {
    return $SessionDrillResultsTable(attachedDatabase, alias);
  }
}

class SessionDrillResultRow extends DataClass
    implements Insertable<SessionDrillResultRow> {
  final int id;
  final String sessionId;
  final int orderIndex;
  final String drillId;
  final String drillNameSnapshot;
  final String category;
  final String status;
  final int plannedSets;
  final int? plannedReps;
  final int? plannedDurationSeconds;
  final int actualSets;
  final int actualRepsTotal;
  final int? attemptsTotal;
  final int activeSeconds;
  final bool modified;
  final int xpEarned;
  const SessionDrillResultRow({
    required this.id,
    required this.sessionId,
    required this.orderIndex,
    required this.drillId,
    required this.drillNameSnapshot,
    required this.category,
    required this.status,
    required this.plannedSets,
    this.plannedReps,
    this.plannedDurationSeconds,
    required this.actualSets,
    required this.actualRepsTotal,
    this.attemptsTotal,
    required this.activeSeconds,
    required this.modified,
    required this.xpEarned,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['order_index'] = Variable<int>(orderIndex);
    map['drill_id'] = Variable<String>(drillId);
    map['drill_name_snapshot'] = Variable<String>(drillNameSnapshot);
    map['category'] = Variable<String>(category);
    map['status'] = Variable<String>(status);
    map['planned_sets'] = Variable<int>(plannedSets);
    if (!nullToAbsent || plannedReps != null) {
      map['planned_reps'] = Variable<int>(plannedReps);
    }
    if (!nullToAbsent || plannedDurationSeconds != null) {
      map['planned_duration_seconds'] = Variable<int>(plannedDurationSeconds);
    }
    map['actual_sets'] = Variable<int>(actualSets);
    map['actual_reps_total'] = Variable<int>(actualRepsTotal);
    if (!nullToAbsent || attemptsTotal != null) {
      map['attempts_total'] = Variable<int>(attemptsTotal);
    }
    map['active_seconds'] = Variable<int>(activeSeconds);
    map['modified'] = Variable<bool>(modified);
    map['xp_earned'] = Variable<int>(xpEarned);
    return map;
  }

  SessionDrillResultsCompanion toCompanion(bool nullToAbsent) {
    return SessionDrillResultsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      orderIndex: Value(orderIndex),
      drillId: Value(drillId),
      drillNameSnapshot: Value(drillNameSnapshot),
      category: Value(category),
      status: Value(status),
      plannedSets: Value(plannedSets),
      plannedReps: plannedReps == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedReps),
      plannedDurationSeconds: plannedDurationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedDurationSeconds),
      actualSets: Value(actualSets),
      actualRepsTotal: Value(actualRepsTotal),
      attemptsTotal: attemptsTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(attemptsTotal),
      activeSeconds: Value(activeSeconds),
      modified: Value(modified),
      xpEarned: Value(xpEarned),
    );
  }

  factory SessionDrillResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionDrillResultRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      drillId: serializer.fromJson<String>(json['drillId']),
      drillNameSnapshot: serializer.fromJson<String>(json['drillNameSnapshot']),
      category: serializer.fromJson<String>(json['category']),
      status: serializer.fromJson<String>(json['status']),
      plannedSets: serializer.fromJson<int>(json['plannedSets']),
      plannedReps: serializer.fromJson<int?>(json['plannedReps']),
      plannedDurationSeconds: serializer.fromJson<int?>(
        json['plannedDurationSeconds'],
      ),
      actualSets: serializer.fromJson<int>(json['actualSets']),
      actualRepsTotal: serializer.fromJson<int>(json['actualRepsTotal']),
      attemptsTotal: serializer.fromJson<int?>(json['attemptsTotal']),
      activeSeconds: serializer.fromJson<int>(json['activeSeconds']),
      modified: serializer.fromJson<bool>(json['modified']),
      xpEarned: serializer.fromJson<int>(json['xpEarned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'drillId': serializer.toJson<String>(drillId),
      'drillNameSnapshot': serializer.toJson<String>(drillNameSnapshot),
      'category': serializer.toJson<String>(category),
      'status': serializer.toJson<String>(status),
      'plannedSets': serializer.toJson<int>(plannedSets),
      'plannedReps': serializer.toJson<int?>(plannedReps),
      'plannedDurationSeconds': serializer.toJson<int?>(plannedDurationSeconds),
      'actualSets': serializer.toJson<int>(actualSets),
      'actualRepsTotal': serializer.toJson<int>(actualRepsTotal),
      'attemptsTotal': serializer.toJson<int?>(attemptsTotal),
      'activeSeconds': serializer.toJson<int>(activeSeconds),
      'modified': serializer.toJson<bool>(modified),
      'xpEarned': serializer.toJson<int>(xpEarned),
    };
  }

  SessionDrillResultRow copyWith({
    int? id,
    String? sessionId,
    int? orderIndex,
    String? drillId,
    String? drillNameSnapshot,
    String? category,
    String? status,
    int? plannedSets,
    Value<int?> plannedReps = const Value.absent(),
    Value<int?> plannedDurationSeconds = const Value.absent(),
    int? actualSets,
    int? actualRepsTotal,
    Value<int?> attemptsTotal = const Value.absent(),
    int? activeSeconds,
    bool? modified,
    int? xpEarned,
  }) => SessionDrillResultRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    orderIndex: orderIndex ?? this.orderIndex,
    drillId: drillId ?? this.drillId,
    drillNameSnapshot: drillNameSnapshot ?? this.drillNameSnapshot,
    category: category ?? this.category,
    status: status ?? this.status,
    plannedSets: plannedSets ?? this.plannedSets,
    plannedReps: plannedReps.present ? plannedReps.value : this.plannedReps,
    plannedDurationSeconds: plannedDurationSeconds.present
        ? plannedDurationSeconds.value
        : this.plannedDurationSeconds,
    actualSets: actualSets ?? this.actualSets,
    actualRepsTotal: actualRepsTotal ?? this.actualRepsTotal,
    attemptsTotal: attemptsTotal.present
        ? attemptsTotal.value
        : this.attemptsTotal,
    activeSeconds: activeSeconds ?? this.activeSeconds,
    modified: modified ?? this.modified,
    xpEarned: xpEarned ?? this.xpEarned,
  );
  SessionDrillResultRow copyWithCompanion(SessionDrillResultsCompanion data) {
    return SessionDrillResultRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      drillId: data.drillId.present ? data.drillId.value : this.drillId,
      drillNameSnapshot: data.drillNameSnapshot.present
          ? data.drillNameSnapshot.value
          : this.drillNameSnapshot,
      category: data.category.present ? data.category.value : this.category,
      status: data.status.present ? data.status.value : this.status,
      plannedSets: data.plannedSets.present
          ? data.plannedSets.value
          : this.plannedSets,
      plannedReps: data.plannedReps.present
          ? data.plannedReps.value
          : this.plannedReps,
      plannedDurationSeconds: data.plannedDurationSeconds.present
          ? data.plannedDurationSeconds.value
          : this.plannedDurationSeconds,
      actualSets: data.actualSets.present
          ? data.actualSets.value
          : this.actualSets,
      actualRepsTotal: data.actualRepsTotal.present
          ? data.actualRepsTotal.value
          : this.actualRepsTotal,
      attemptsTotal: data.attemptsTotal.present
          ? data.attemptsTotal.value
          : this.attemptsTotal,
      activeSeconds: data.activeSeconds.present
          ? data.activeSeconds.value
          : this.activeSeconds,
      modified: data.modified.present ? data.modified.value : this.modified,
      xpEarned: data.xpEarned.present ? data.xpEarned.value : this.xpEarned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionDrillResultRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('drillId: $drillId, ')
          ..write('drillNameSnapshot: $drillNameSnapshot, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('plannedSets: $plannedSets, ')
          ..write('plannedReps: $plannedReps, ')
          ..write('plannedDurationSeconds: $plannedDurationSeconds, ')
          ..write('actualSets: $actualSets, ')
          ..write('actualRepsTotal: $actualRepsTotal, ')
          ..write('attemptsTotal: $attemptsTotal, ')
          ..write('activeSeconds: $activeSeconds, ')
          ..write('modified: $modified, ')
          ..write('xpEarned: $xpEarned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    orderIndex,
    drillId,
    drillNameSnapshot,
    category,
    status,
    plannedSets,
    plannedReps,
    plannedDurationSeconds,
    actualSets,
    actualRepsTotal,
    attemptsTotal,
    activeSeconds,
    modified,
    xpEarned,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionDrillResultRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.orderIndex == this.orderIndex &&
          other.drillId == this.drillId &&
          other.drillNameSnapshot == this.drillNameSnapshot &&
          other.category == this.category &&
          other.status == this.status &&
          other.plannedSets == this.plannedSets &&
          other.plannedReps == this.plannedReps &&
          other.plannedDurationSeconds == this.plannedDurationSeconds &&
          other.actualSets == this.actualSets &&
          other.actualRepsTotal == this.actualRepsTotal &&
          other.attemptsTotal == this.attemptsTotal &&
          other.activeSeconds == this.activeSeconds &&
          other.modified == this.modified &&
          other.xpEarned == this.xpEarned);
}

class SessionDrillResultsCompanion
    extends UpdateCompanion<SessionDrillResultRow> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<int> orderIndex;
  final Value<String> drillId;
  final Value<String> drillNameSnapshot;
  final Value<String> category;
  final Value<String> status;
  final Value<int> plannedSets;
  final Value<int?> plannedReps;
  final Value<int?> plannedDurationSeconds;
  final Value<int> actualSets;
  final Value<int> actualRepsTotal;
  final Value<int?> attemptsTotal;
  final Value<int> activeSeconds;
  final Value<bool> modified;
  final Value<int> xpEarned;
  const SessionDrillResultsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.drillId = const Value.absent(),
    this.drillNameSnapshot = const Value.absent(),
    this.category = const Value.absent(),
    this.status = const Value.absent(),
    this.plannedSets = const Value.absent(),
    this.plannedReps = const Value.absent(),
    this.plannedDurationSeconds = const Value.absent(),
    this.actualSets = const Value.absent(),
    this.actualRepsTotal = const Value.absent(),
    this.attemptsTotal = const Value.absent(),
    this.activeSeconds = const Value.absent(),
    this.modified = const Value.absent(),
    this.xpEarned = const Value.absent(),
  });
  SessionDrillResultsCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required int orderIndex,
    required String drillId,
    required String drillNameSnapshot,
    required String category,
    required String status,
    required int plannedSets,
    this.plannedReps = const Value.absent(),
    this.plannedDurationSeconds = const Value.absent(),
    this.actualSets = const Value.absent(),
    this.actualRepsTotal = const Value.absent(),
    this.attemptsTotal = const Value.absent(),
    this.activeSeconds = const Value.absent(),
    this.modified = const Value.absent(),
    this.xpEarned = const Value.absent(),
  }) : sessionId = Value(sessionId),
       orderIndex = Value(orderIndex),
       drillId = Value(drillId),
       drillNameSnapshot = Value(drillNameSnapshot),
       category = Value(category),
       status = Value(status),
       plannedSets = Value(plannedSets);
  static Insertable<SessionDrillResultRow> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<int>? orderIndex,
    Expression<String>? drillId,
    Expression<String>? drillNameSnapshot,
    Expression<String>? category,
    Expression<String>? status,
    Expression<int>? plannedSets,
    Expression<int>? plannedReps,
    Expression<int>? plannedDurationSeconds,
    Expression<int>? actualSets,
    Expression<int>? actualRepsTotal,
    Expression<int>? attemptsTotal,
    Expression<int>? activeSeconds,
    Expression<bool>? modified,
    Expression<int>? xpEarned,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (drillId != null) 'drill_id': drillId,
      if (drillNameSnapshot != null) 'drill_name_snapshot': drillNameSnapshot,
      if (category != null) 'category': category,
      if (status != null) 'status': status,
      if (plannedSets != null) 'planned_sets': plannedSets,
      if (plannedReps != null) 'planned_reps': plannedReps,
      if (plannedDurationSeconds != null)
        'planned_duration_seconds': plannedDurationSeconds,
      if (actualSets != null) 'actual_sets': actualSets,
      if (actualRepsTotal != null) 'actual_reps_total': actualRepsTotal,
      if (attemptsTotal != null) 'attempts_total': attemptsTotal,
      if (activeSeconds != null) 'active_seconds': activeSeconds,
      if (modified != null) 'modified': modified,
      if (xpEarned != null) 'xp_earned': xpEarned,
    });
  }

  SessionDrillResultsCompanion copyWith({
    Value<int>? id,
    Value<String>? sessionId,
    Value<int>? orderIndex,
    Value<String>? drillId,
    Value<String>? drillNameSnapshot,
    Value<String>? category,
    Value<String>? status,
    Value<int>? plannedSets,
    Value<int?>? plannedReps,
    Value<int?>? plannedDurationSeconds,
    Value<int>? actualSets,
    Value<int>? actualRepsTotal,
    Value<int?>? attemptsTotal,
    Value<int>? activeSeconds,
    Value<bool>? modified,
    Value<int>? xpEarned,
  }) {
    return SessionDrillResultsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      orderIndex: orderIndex ?? this.orderIndex,
      drillId: drillId ?? this.drillId,
      drillNameSnapshot: drillNameSnapshot ?? this.drillNameSnapshot,
      category: category ?? this.category,
      status: status ?? this.status,
      plannedSets: plannedSets ?? this.plannedSets,
      plannedReps: plannedReps ?? this.plannedReps,
      plannedDurationSeconds:
          plannedDurationSeconds ?? this.plannedDurationSeconds,
      actualSets: actualSets ?? this.actualSets,
      actualRepsTotal: actualRepsTotal ?? this.actualRepsTotal,
      attemptsTotal: attemptsTotal ?? this.attemptsTotal,
      activeSeconds: activeSeconds ?? this.activeSeconds,
      modified: modified ?? this.modified,
      xpEarned: xpEarned ?? this.xpEarned,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (drillId.present) {
      map['drill_id'] = Variable<String>(drillId.value);
    }
    if (drillNameSnapshot.present) {
      map['drill_name_snapshot'] = Variable<String>(drillNameSnapshot.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (plannedSets.present) {
      map['planned_sets'] = Variable<int>(plannedSets.value);
    }
    if (plannedReps.present) {
      map['planned_reps'] = Variable<int>(plannedReps.value);
    }
    if (plannedDurationSeconds.present) {
      map['planned_duration_seconds'] = Variable<int>(
        plannedDurationSeconds.value,
      );
    }
    if (actualSets.present) {
      map['actual_sets'] = Variable<int>(actualSets.value);
    }
    if (actualRepsTotal.present) {
      map['actual_reps_total'] = Variable<int>(actualRepsTotal.value);
    }
    if (attemptsTotal.present) {
      map['attempts_total'] = Variable<int>(attemptsTotal.value);
    }
    if (activeSeconds.present) {
      map['active_seconds'] = Variable<int>(activeSeconds.value);
    }
    if (modified.present) {
      map['modified'] = Variable<bool>(modified.value);
    }
    if (xpEarned.present) {
      map['xp_earned'] = Variable<int>(xpEarned.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionDrillResultsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('drillId: $drillId, ')
          ..write('drillNameSnapshot: $drillNameSnapshot, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('plannedSets: $plannedSets, ')
          ..write('plannedReps: $plannedReps, ')
          ..write('plannedDurationSeconds: $plannedDurationSeconds, ')
          ..write('actualSets: $actualSets, ')
          ..write('actualRepsTotal: $actualRepsTotal, ')
          ..write('attemptsTotal: $attemptsTotal, ')
          ..write('activeSeconds: $activeSeconds, ')
          ..write('modified: $modified, ')
          ..write('xpEarned: $xpEarned')
          ..write(')'))
        .toString();
  }
}

class $XpEventsTable extends XpEvents
    with TableInfo<$XpEventsTable, XpEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XpEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  @override
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    sourceRef,
    amount,
    localDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xp_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<XpEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceRefMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  XpEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XpEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $XpEventsTable createAlias(String alias) {
    return $XpEventsTable(attachedDatabase, alias);
  }
}

class XpEventRow extends DataClass implements Insertable<XpEventRow> {
  final int id;
  final String source;
  final String sourceRef;
  final int amount;
  final String localDate;
  final DateTime createdAt;
  const XpEventRow({
    required this.id,
    required this.source,
    required this.sourceRef,
    required this.amount,
    required this.localDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<String>(source);
    map['source_ref'] = Variable<String>(sourceRef);
    map['amount'] = Variable<int>(amount);
    map['local_date'] = Variable<String>(localDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  XpEventsCompanion toCompanion(bool nullToAbsent) {
    return XpEventsCompanion(
      id: Value(id),
      source: Value(source),
      sourceRef: Value(sourceRef),
      amount: Value(amount),
      localDate: Value(localDate),
      createdAt: Value(createdAt),
    );
  }

  factory XpEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XpEventRow(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      sourceRef: serializer.fromJson<String>(json['sourceRef']),
      amount: serializer.fromJson<int>(json['amount']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(source),
      'sourceRef': serializer.toJson<String>(sourceRef),
      'amount': serializer.toJson<int>(amount),
      'localDate': serializer.toJson<String>(localDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  XpEventRow copyWith({
    int? id,
    String? source,
    String? sourceRef,
    int? amount,
    String? localDate,
    DateTime? createdAt,
  }) => XpEventRow(
    id: id ?? this.id,
    source: source ?? this.source,
    sourceRef: sourceRef ?? this.sourceRef,
    amount: amount ?? this.amount,
    localDate: localDate ?? this.localDate,
    createdAt: createdAt ?? this.createdAt,
  );
  XpEventRow copyWithCompanion(XpEventsCompanion data) {
    return XpEventRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      amount: data.amount.present ? data.amount.value : this.amount,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XpEventRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('amount: $amount, ')
          ..write('localDate: $localDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, source, sourceRef, amount, localDate, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XpEventRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.sourceRef == this.sourceRef &&
          other.amount == this.amount &&
          other.localDate == this.localDate &&
          other.createdAt == this.createdAt);
}

class XpEventsCompanion extends UpdateCompanion<XpEventRow> {
  final Value<int> id;
  final Value<String> source;
  final Value<String> sourceRef;
  final Value<int> amount;
  final Value<String> localDate;
  final Value<DateTime> createdAt;
  const XpEventsCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.amount = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  XpEventsCompanion.insert({
    this.id = const Value.absent(),
    required String source,
    required String sourceRef,
    required int amount,
    required String localDate,
    required DateTime createdAt,
  }) : source = Value(source),
       sourceRef = Value(sourceRef),
       amount = Value(amount),
       localDate = Value(localDate),
       createdAt = Value(createdAt);
  static Insertable<XpEventRow> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? sourceRef,
    Expression<int>? amount,
    Expression<String>? localDate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (amount != null) 'amount': amount,
      if (localDate != null) 'local_date': localDate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  XpEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? source,
    Value<String>? sourceRef,
    Value<int>? amount,
    Value<String>? localDate,
    Value<DateTime>? createdAt,
  }) {
    return XpEventsCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      sourceRef: sourceRef ?? this.sourceRef,
      amount: amount ?? this.amount,
      localDate: localDate ?? this.localDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XpEventsCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('amount: $amount, ')
          ..write('localDate: $localDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ChallengeInstancesTable extends ChallengeInstances
    with TableInfo<$ChallengeInstancesTable, ChallengeInstanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengeInstancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodKeyMeta = const VerificationMeta(
    'periodKey',
  );
  @override
  late final GeneratedColumn<String> periodKey = GeneratedColumn<String>(
    'period_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricMeta = const VerificationMeta('metric');
  @override
  late final GeneratedColumn<String> metric = GeneratedColumn<String>(
    'metric',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardXpMeta = const VerificationMeta(
    'rewardXp',
  );
  @override
  late final GeneratedColumn<int> rewardXp = GeneratedColumn<int>(
    'reward_xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    period,
    periodKey,
    startDate,
    endDate,
    metric,
    category,
    target,
    rewardXp,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenge_instances';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallengeInstanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('period_key')) {
      context.handle(
        _periodKeyMeta,
        periodKey.isAcceptableOrUnknown(data['period_key']!, _periodKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_periodKeyMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('metric')) {
      context.handle(
        _metricMeta,
        metric.isAcceptableOrUnknown(data['metric']!, _metricMeta),
      );
    } else if (isInserting) {
      context.missing(_metricMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('reward_xp')) {
      context.handle(
        _rewardXpMeta,
        rewardXp.isAcceptableOrUnknown(data['reward_xp']!, _rewardXpMeta),
      );
    } else if (isInserting) {
      context.missing(_rewardXpMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {templateId, periodKey},
  ];
  @override
  ChallengeInstanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallengeInstanceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period'],
      )!,
      periodKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_key'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      metric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      rewardXp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_xp'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $ChallengeInstancesTable createAlias(String alias) {
    return $ChallengeInstancesTable(attachedDatabase, alias);
  }
}

class ChallengeInstanceRow extends DataClass
    implements Insertable<ChallengeInstanceRow> {
  final String id;
  final String templateId;
  final String period;
  final String periodKey;
  final String startDate;
  final String endDate;
  final String metric;
  final String? category;
  final int target;
  final int rewardXp;
  final DateTime? completedAt;
  const ChallengeInstanceRow({
    required this.id,
    required this.templateId,
    required this.period,
    required this.periodKey,
    required this.startDate,
    required this.endDate,
    required this.metric,
    this.category,
    required this.target,
    required this.rewardXp,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    map['period'] = Variable<String>(period);
    map['period_key'] = Variable<String>(periodKey);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['metric'] = Variable<String>(metric);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['target'] = Variable<int>(target);
    map['reward_xp'] = Variable<int>(rewardXp);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  ChallengeInstancesCompanion toCompanion(bool nullToAbsent) {
    return ChallengeInstancesCompanion(
      id: Value(id),
      templateId: Value(templateId),
      period: Value(period),
      periodKey: Value(periodKey),
      startDate: Value(startDate),
      endDate: Value(endDate),
      metric: Value(metric),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      target: Value(target),
      rewardXp: Value(rewardXp),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory ChallengeInstanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallengeInstanceRow(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      period: serializer.fromJson<String>(json['period']),
      periodKey: serializer.fromJson<String>(json['periodKey']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      metric: serializer.fromJson<String>(json['metric']),
      category: serializer.fromJson<String?>(json['category']),
      target: serializer.fromJson<int>(json['target']),
      rewardXp: serializer.fromJson<int>(json['rewardXp']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'period': serializer.toJson<String>(period),
      'periodKey': serializer.toJson<String>(periodKey),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'metric': serializer.toJson<String>(metric),
      'category': serializer.toJson<String?>(category),
      'target': serializer.toJson<int>(target),
      'rewardXp': serializer.toJson<int>(rewardXp),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  ChallengeInstanceRow copyWith({
    String? id,
    String? templateId,
    String? period,
    String? periodKey,
    String? startDate,
    String? endDate,
    String? metric,
    Value<String?> category = const Value.absent(),
    int? target,
    int? rewardXp,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => ChallengeInstanceRow(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    period: period ?? this.period,
    periodKey: periodKey ?? this.periodKey,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    metric: metric ?? this.metric,
    category: category.present ? category.value : this.category,
    target: target ?? this.target,
    rewardXp: rewardXp ?? this.rewardXp,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  ChallengeInstanceRow copyWithCompanion(ChallengeInstancesCompanion data) {
    return ChallengeInstanceRow(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      period: data.period.present ? data.period.value : this.period,
      periodKey: data.periodKey.present ? data.periodKey.value : this.periodKey,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      metric: data.metric.present ? data.metric.value : this.metric,
      category: data.category.present ? data.category.value : this.category,
      target: data.target.present ? data.target.value : this.target,
      rewardXp: data.rewardXp.present ? data.rewardXp.value : this.rewardXp,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeInstanceRow(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('period: $period, ')
          ..write('periodKey: $periodKey, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('metric: $metric, ')
          ..write('category: $category, ')
          ..write('target: $target, ')
          ..write('rewardXp: $rewardXp, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    period,
    periodKey,
    startDate,
    endDate,
    metric,
    category,
    target,
    rewardXp,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallengeInstanceRow &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.period == this.period &&
          other.periodKey == this.periodKey &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.metric == this.metric &&
          other.category == this.category &&
          other.target == this.target &&
          other.rewardXp == this.rewardXp &&
          other.completedAt == this.completedAt);
}

class ChallengeInstancesCompanion
    extends UpdateCompanion<ChallengeInstanceRow> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<String> period;
  final Value<String> periodKey;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<String> metric;
  final Value<String?> category;
  final Value<int> target;
  final Value<int> rewardXp;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const ChallengeInstancesCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.period = const Value.absent(),
    this.periodKey = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.metric = const Value.absent(),
    this.category = const Value.absent(),
    this.target = const Value.absent(),
    this.rewardXp = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChallengeInstancesCompanion.insert({
    required String id,
    required String templateId,
    required String period,
    required String periodKey,
    required String startDate,
    required String endDate,
    required String metric,
    this.category = const Value.absent(),
    required int target,
    required int rewardXp,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       templateId = Value(templateId),
       period = Value(period),
       periodKey = Value(periodKey),
       startDate = Value(startDate),
       endDate = Value(endDate),
       metric = Value(metric),
       target = Value(target),
       rewardXp = Value(rewardXp);
  static Insertable<ChallengeInstanceRow> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<String>? period,
    Expression<String>? periodKey,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? metric,
    Expression<String>? category,
    Expression<int>? target,
    Expression<int>? rewardXp,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (period != null) 'period': period,
      if (periodKey != null) 'period_key': periodKey,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (metric != null) 'metric': metric,
      if (category != null) 'category': category,
      if (target != null) 'target': target,
      if (rewardXp != null) 'reward_xp': rewardXp,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChallengeInstancesCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<String>? period,
    Value<String>? periodKey,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<String>? metric,
    Value<String?>? category,
    Value<int>? target,
    Value<int>? rewardXp,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return ChallengeInstancesCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      period: period ?? this.period,
      periodKey: periodKey ?? this.periodKey,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      metric: metric ?? this.metric,
      category: category ?? this.category,
      target: target ?? this.target,
      rewardXp: rewardXp ?? this.rewardXp,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (periodKey.present) {
      map['period_key'] = Variable<String>(periodKey.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (metric.present) {
      map['metric'] = Variable<String>(metric.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (rewardXp.present) {
      map['reward_xp'] = Variable<int>(rewardXp.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeInstancesCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('period: $period, ')
          ..write('periodKey: $periodKey, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('metric: $metric, ')
          ..write('category: $category, ')
          ..write('target: $target, ')
          ..write('rewardXp: $rewardXp, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementUnlocksTable extends AchievementUnlocks
    with TableInfo<$AchievementUnlocksTable, AchievementUnlockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementUnlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [achievementId, unlockedAt, sessionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievement_unlocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementUnlockRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  AchievementUnlockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementUnlockRow(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
    );
  }

  @override
  $AchievementUnlocksTable createAlias(String alias) {
    return $AchievementUnlocksTable(attachedDatabase, alias);
  }
}

class AchievementUnlockRow extends DataClass
    implements Insertable<AchievementUnlockRow> {
  final String achievementId;
  final DateTime unlockedAt;
  final String? sessionId;
  const AchievementUnlockRow({
    required this.achievementId,
    required this.unlockedAt,
    this.sessionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    return map;
  }

  AchievementUnlocksCompanion toCompanion(bool nullToAbsent) {
    return AchievementUnlocksCompanion(
      achievementId: Value(achievementId),
      unlockedAt: Value(unlockedAt),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
    );
  }

  factory AchievementUnlockRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementUnlockRow(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
      'sessionId': serializer.toJson<String?>(sessionId),
    };
  }

  AchievementUnlockRow copyWith({
    String? achievementId,
    DateTime? unlockedAt,
    Value<String?> sessionId = const Value.absent(),
  }) => AchievementUnlockRow(
    achievementId: achievementId ?? this.achievementId,
    unlockedAt: unlockedAt ?? this.unlockedAt,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
  );
  AchievementUnlockRow copyWithCompanion(AchievementUnlocksCompanion data) {
    return AchievementUnlockRow(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementUnlockRow(')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(achievementId, unlockedAt, sessionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementUnlockRow &&
          other.achievementId == this.achievementId &&
          other.unlockedAt == this.unlockedAt &&
          other.sessionId == this.sessionId);
}

class AchievementUnlocksCompanion
    extends UpdateCompanion<AchievementUnlockRow> {
  final Value<String> achievementId;
  final Value<DateTime> unlockedAt;
  final Value<String?> sessionId;
  final Value<int> rowid;
  const AchievementUnlocksCompanion({
    this.achievementId = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementUnlocksCompanion.insert({
    required String achievementId,
    required DateTime unlockedAt,
    this.sessionId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId),
       unlockedAt = Value(unlockedAt);
  static Insertable<AchievementUnlockRow> custom({
    Expression<String>? achievementId,
    Expression<DateTime>? unlockedAt,
    Expression<String>? sessionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (sessionId != null) 'session_id': sessionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementUnlocksCompanion copyWith({
    Value<String>? achievementId,
    Value<DateTime>? unlockedAt,
    Value<String?>? sessionId,
    Value<int>? rowid,
  }) {
    return AchievementUnlocksCompanion(
      achievementId: achievementId ?? this.achievementId,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      sessionId: sessionId ?? this.sessionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementUnlocksCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('sessionId: $sessionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomWorkoutsTable extends CustomWorkouts
    with TableInfo<$CustomWorkoutsTable, CustomWorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomWorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _primaryCategoryMeta = const VerificationMeta(
    'primaryCategory',
  );
  @override
  late final GeneratedColumn<String> primaryCategory = GeneratedColumn<String>(
    'primary_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('intermediate'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    primaryCategory,
    difficulty,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomWorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('primary_category')) {
      context.handle(
        _primaryCategoryMeta,
        primaryCategory.isAcceptableOrUnknown(
          data['primary_category']!,
          _primaryCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryCategoryMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomWorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomWorkoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      primaryCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_category'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CustomWorkoutsTable createAlias(String alias) {
    return $CustomWorkoutsTable(attachedDatabase, alias);
  }
}

class CustomWorkoutRow extends DataClass
    implements Insertable<CustomWorkoutRow> {
  final String id;
  final String name;
  final String description;
  final String primaryCategory;
  final String difficulty;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CustomWorkoutRow({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryCategory,
    required this.difficulty,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['primary_category'] = Variable<String>(primaryCategory);
    map['difficulty'] = Variable<String>(difficulty);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomWorkoutsCompanion toCompanion(bool nullToAbsent) {
    return CustomWorkoutsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      primaryCategory: Value(primaryCategory),
      difficulty: Value(difficulty),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CustomWorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomWorkoutRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      primaryCategory: serializer.fromJson<String>(json['primaryCategory']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'primaryCategory': serializer.toJson<String>(primaryCategory),
      'difficulty': serializer.toJson<String>(difficulty),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CustomWorkoutRow copyWith({
    String? id,
    String? name,
    String? description,
    String? primaryCategory,
    String? difficulty,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CustomWorkoutRow(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    primaryCategory: primaryCategory ?? this.primaryCategory,
    difficulty: difficulty ?? this.difficulty,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CustomWorkoutRow copyWithCompanion(CustomWorkoutsCompanion data) {
    return CustomWorkoutRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      primaryCategory: data.primaryCategory.present
          ? data.primaryCategory.value
          : this.primaryCategory,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomWorkoutRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('primaryCategory: $primaryCategory, ')
          ..write('difficulty: $difficulty, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    primaryCategory,
    difficulty,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomWorkoutRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.primaryCategory == this.primaryCategory &&
          other.difficulty == this.difficulty &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomWorkoutsCompanion extends UpdateCompanion<CustomWorkoutRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> primaryCategory;
  final Value<String> difficulty;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CustomWorkoutsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.primaryCategory = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomWorkoutsCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    required String primaryCategory,
    this.difficulty = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       primaryCategory = Value(primaryCategory),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CustomWorkoutRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? primaryCategory,
    Expression<String>? difficulty,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (primaryCategory != null) 'primary_category': primaryCategory,
      if (difficulty != null) 'difficulty': difficulty,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomWorkoutsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? primaryCategory,
    Value<String>? difficulty,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CustomWorkoutsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      difficulty: difficulty ?? this.difficulty,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (primaryCategory.present) {
      map['primary_category'] = Variable<String>(primaryCategory.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomWorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('primaryCategory: $primaryCategory, ')
          ..write('difficulty: $difficulty, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomWorkoutItemsTable extends CustomWorkoutItems
    with TableInfo<$CustomWorkoutItemsTable, CustomWorkoutItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomWorkoutItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _customWorkoutIdMeta = const VerificationMeta(
    'customWorkoutId',
  );
  @override
  late final GeneratedColumn<String> customWorkoutId = GeneratedColumn<String>(
    'custom_workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES custom_workouts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drillIdMeta = const VerificationMeta(
    'drillId',
  );
  @override
  late final GeneratedColumn<String> drillId = GeneratedColumn<String>(
    'drill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restAfterSecondsMeta = const VerificationMeta(
    'restAfterSeconds',
  );
  @override
  late final GeneratedColumn<int> restAfterSeconds = GeneratedColumn<int>(
    'rest_after_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(45),
  );
  static const VerificationMeta _restBetweenSetsSecondsMeta =
      const VerificationMeta('restBetweenSetsSeconds');
  @override
  late final GeneratedColumn<int> restBetweenSetsSeconds = GeneratedColumn<int>(
    'rest_between_sets_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customWorkoutId,
    orderIndex,
    drillId,
    sets,
    reps,
    durationSeconds,
    restAfterSeconds,
    restBetweenSetsSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_workout_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomWorkoutItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('custom_workout_id')) {
      context.handle(
        _customWorkoutIdMeta,
        customWorkoutId.isAcceptableOrUnknown(
          data['custom_workout_id']!,
          _customWorkoutIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customWorkoutIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('drill_id')) {
      context.handle(
        _drillIdMeta,
        drillId.isAcceptableOrUnknown(data['drill_id']!, _drillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drillIdMeta);
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    } else if (isInserting) {
      context.missing(_setsMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('rest_after_seconds')) {
      context.handle(
        _restAfterSecondsMeta,
        restAfterSeconds.isAcceptableOrUnknown(
          data['rest_after_seconds']!,
          _restAfterSecondsMeta,
        ),
      );
    }
    if (data.containsKey('rest_between_sets_seconds')) {
      context.handle(
        _restBetweenSetsSecondsMeta,
        restBetweenSetsSeconds.isAcceptableOrUnknown(
          data['rest_between_sets_seconds']!,
          _restBetweenSetsSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomWorkoutItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomWorkoutItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      customWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_workout_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      drillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drill_id'],
      )!,
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      restAfterSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_after_seconds'],
      )!,
      restBetweenSetsSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_between_sets_seconds'],
      )!,
    );
  }

  @override
  $CustomWorkoutItemsTable createAlias(String alias) {
    return $CustomWorkoutItemsTable(attachedDatabase, alias);
  }
}

class CustomWorkoutItemRow extends DataClass
    implements Insertable<CustomWorkoutItemRow> {
  final int id;
  final String customWorkoutId;
  final int orderIndex;
  final String drillId;
  final int sets;
  final int? reps;
  final int? durationSeconds;
  final int restAfterSeconds;
  final int restBetweenSetsSeconds;
  const CustomWorkoutItemRow({
    required this.id,
    required this.customWorkoutId,
    required this.orderIndex,
    required this.drillId,
    required this.sets,
    this.reps,
    this.durationSeconds,
    required this.restAfterSeconds,
    required this.restBetweenSetsSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['custom_workout_id'] = Variable<String>(customWorkoutId);
    map['order_index'] = Variable<int>(orderIndex);
    map['drill_id'] = Variable<String>(drillId);
    map['sets'] = Variable<int>(sets);
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    map['rest_after_seconds'] = Variable<int>(restAfterSeconds);
    map['rest_between_sets_seconds'] = Variable<int>(restBetweenSetsSeconds);
    return map;
  }

  CustomWorkoutItemsCompanion toCompanion(bool nullToAbsent) {
    return CustomWorkoutItemsCompanion(
      id: Value(id),
      customWorkoutId: Value(customWorkoutId),
      orderIndex: Value(orderIndex),
      drillId: Value(drillId),
      sets: Value(sets),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      restAfterSeconds: Value(restAfterSeconds),
      restBetweenSetsSeconds: Value(restBetweenSetsSeconds),
    );
  }

  factory CustomWorkoutItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomWorkoutItemRow(
      id: serializer.fromJson<int>(json['id']),
      customWorkoutId: serializer.fromJson<String>(json['customWorkoutId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      drillId: serializer.fromJson<String>(json['drillId']),
      sets: serializer.fromJson<int>(json['sets']),
      reps: serializer.fromJson<int?>(json['reps']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      restAfterSeconds: serializer.fromJson<int>(json['restAfterSeconds']),
      restBetweenSetsSeconds: serializer.fromJson<int>(
        json['restBetweenSetsSeconds'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'customWorkoutId': serializer.toJson<String>(customWorkoutId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'drillId': serializer.toJson<String>(drillId),
      'sets': serializer.toJson<int>(sets),
      'reps': serializer.toJson<int?>(reps),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'restAfterSeconds': serializer.toJson<int>(restAfterSeconds),
      'restBetweenSetsSeconds': serializer.toJson<int>(restBetweenSetsSeconds),
    };
  }

  CustomWorkoutItemRow copyWith({
    int? id,
    String? customWorkoutId,
    int? orderIndex,
    String? drillId,
    int? sets,
    Value<int?> reps = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    int? restAfterSeconds,
    int? restBetweenSetsSeconds,
  }) => CustomWorkoutItemRow(
    id: id ?? this.id,
    customWorkoutId: customWorkoutId ?? this.customWorkoutId,
    orderIndex: orderIndex ?? this.orderIndex,
    drillId: drillId ?? this.drillId,
    sets: sets ?? this.sets,
    reps: reps.present ? reps.value : this.reps,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    restAfterSeconds: restAfterSeconds ?? this.restAfterSeconds,
    restBetweenSetsSeconds:
        restBetweenSetsSeconds ?? this.restBetweenSetsSeconds,
  );
  CustomWorkoutItemRow copyWithCompanion(CustomWorkoutItemsCompanion data) {
    return CustomWorkoutItemRow(
      id: data.id.present ? data.id.value : this.id,
      customWorkoutId: data.customWorkoutId.present
          ? data.customWorkoutId.value
          : this.customWorkoutId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      drillId: data.drillId.present ? data.drillId.value : this.drillId,
      sets: data.sets.present ? data.sets.value : this.sets,
      reps: data.reps.present ? data.reps.value : this.reps,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      restAfterSeconds: data.restAfterSeconds.present
          ? data.restAfterSeconds.value
          : this.restAfterSeconds,
      restBetweenSetsSeconds: data.restBetweenSetsSeconds.present
          ? data.restBetweenSetsSeconds.value
          : this.restBetweenSetsSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomWorkoutItemRow(')
          ..write('id: $id, ')
          ..write('customWorkoutId: $customWorkoutId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('drillId: $drillId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('restAfterSeconds: $restAfterSeconds, ')
          ..write('restBetweenSetsSeconds: $restBetweenSetsSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customWorkoutId,
    orderIndex,
    drillId,
    sets,
    reps,
    durationSeconds,
    restAfterSeconds,
    restBetweenSetsSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomWorkoutItemRow &&
          other.id == this.id &&
          other.customWorkoutId == this.customWorkoutId &&
          other.orderIndex == this.orderIndex &&
          other.drillId == this.drillId &&
          other.sets == this.sets &&
          other.reps == this.reps &&
          other.durationSeconds == this.durationSeconds &&
          other.restAfterSeconds == this.restAfterSeconds &&
          other.restBetweenSetsSeconds == this.restBetweenSetsSeconds);
}

class CustomWorkoutItemsCompanion
    extends UpdateCompanion<CustomWorkoutItemRow> {
  final Value<int> id;
  final Value<String> customWorkoutId;
  final Value<int> orderIndex;
  final Value<String> drillId;
  final Value<int> sets;
  final Value<int?> reps;
  final Value<int?> durationSeconds;
  final Value<int> restAfterSeconds;
  final Value<int> restBetweenSetsSeconds;
  const CustomWorkoutItemsCompanion({
    this.id = const Value.absent(),
    this.customWorkoutId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.drillId = const Value.absent(),
    this.sets = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.restAfterSeconds = const Value.absent(),
    this.restBetweenSetsSeconds = const Value.absent(),
  });
  CustomWorkoutItemsCompanion.insert({
    this.id = const Value.absent(),
    required String customWorkoutId,
    required int orderIndex,
    required String drillId,
    required int sets,
    this.reps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.restAfterSeconds = const Value.absent(),
    this.restBetweenSetsSeconds = const Value.absent(),
  }) : customWorkoutId = Value(customWorkoutId),
       orderIndex = Value(orderIndex),
       drillId = Value(drillId),
       sets = Value(sets);
  static Insertable<CustomWorkoutItemRow> custom({
    Expression<int>? id,
    Expression<String>? customWorkoutId,
    Expression<int>? orderIndex,
    Expression<String>? drillId,
    Expression<int>? sets,
    Expression<int>? reps,
    Expression<int>? durationSeconds,
    Expression<int>? restAfterSeconds,
    Expression<int>? restBetweenSetsSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customWorkoutId != null) 'custom_workout_id': customWorkoutId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (drillId != null) 'drill_id': drillId,
      if (sets != null) 'sets': sets,
      if (reps != null) 'reps': reps,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (restAfterSeconds != null) 'rest_after_seconds': restAfterSeconds,
      if (restBetweenSetsSeconds != null)
        'rest_between_sets_seconds': restBetweenSetsSeconds,
    });
  }

  CustomWorkoutItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? customWorkoutId,
    Value<int>? orderIndex,
    Value<String>? drillId,
    Value<int>? sets,
    Value<int?>? reps,
    Value<int?>? durationSeconds,
    Value<int>? restAfterSeconds,
    Value<int>? restBetweenSetsSeconds,
  }) {
    return CustomWorkoutItemsCompanion(
      id: id ?? this.id,
      customWorkoutId: customWorkoutId ?? this.customWorkoutId,
      orderIndex: orderIndex ?? this.orderIndex,
      drillId: drillId ?? this.drillId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      restAfterSeconds: restAfterSeconds ?? this.restAfterSeconds,
      restBetweenSetsSeconds:
          restBetweenSetsSeconds ?? this.restBetweenSetsSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (customWorkoutId.present) {
      map['custom_workout_id'] = Variable<String>(customWorkoutId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (drillId.present) {
      map['drill_id'] = Variable<String>(drillId.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (restAfterSeconds.present) {
      map['rest_after_seconds'] = Variable<int>(restAfterSeconds.value);
    }
    if (restBetweenSetsSeconds.present) {
      map['rest_between_sets_seconds'] = Variable<int>(
        restBetweenSetsSeconds.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomWorkoutItemsCompanion(')
          ..write('id: $id, ')
          ..write('customWorkoutId: $customWorkoutId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('drillId: $drillId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('restAfterSeconds: $restAfterSeconds, ')
          ..write('restBetweenSetsSeconds: $restBetweenSetsSeconds')
          ..write(')'))
        .toString();
  }
}

class $ActiveSessionsTable extends ActiveSessions
    with TableInfo<$ActiveSessionsTable, ActiveSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActiveSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _snapshotJsonMeta = const VerificationMeta(
    'snapshotJson',
  );
  @override
  late final GeneratedColumn<String> snapshotJson = GeneratedColumn<String>(
    'snapshot_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, snapshotJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_session';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActiveSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('snapshot_json')) {
      context.handle(
        _snapshotJsonMeta,
        snapshotJson.isAcceptableOrUnknown(
          data['snapshot_json']!,
          _snapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActiveSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActiveSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      snapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ActiveSessionsTable createAlias(String alias) {
    return $ActiveSessionsTable(attachedDatabase, alias);
  }
}

class ActiveSessionRow extends DataClass
    implements Insertable<ActiveSessionRow> {
  final int id;
  final String snapshotJson;
  final DateTime updatedAt;
  const ActiveSessionRow({
    required this.id,
    required this.snapshotJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['snapshot_json'] = Variable<String>(snapshotJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ActiveSessionsCompanion toCompanion(bool nullToAbsent) {
    return ActiveSessionsCompanion(
      id: Value(id),
      snapshotJson: Value(snapshotJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory ActiveSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActiveSessionRow(
      id: serializer.fromJson<int>(json['id']),
      snapshotJson: serializer.fromJson<String>(json['snapshotJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'snapshotJson': serializer.toJson<String>(snapshotJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ActiveSessionRow copyWith({
    int? id,
    String? snapshotJson,
    DateTime? updatedAt,
  }) => ActiveSessionRow(
    id: id ?? this.id,
    snapshotJson: snapshotJson ?? this.snapshotJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ActiveSessionRow copyWithCompanion(ActiveSessionsCompanion data) {
    return ActiveSessionRow(
      id: data.id.present ? data.id.value : this.id,
      snapshotJson: data.snapshotJson.present
          ? data.snapshotJson.value
          : this.snapshotJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActiveSessionRow(')
          ..write('id: $id, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, snapshotJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActiveSessionRow &&
          other.id == this.id &&
          other.snapshotJson == this.snapshotJson &&
          other.updatedAt == this.updatedAt);
}

class ActiveSessionsCompanion extends UpdateCompanion<ActiveSessionRow> {
  final Value<int> id;
  final Value<String> snapshotJson;
  final Value<DateTime> updatedAt;
  const ActiveSessionsCompanion({
    this.id = const Value.absent(),
    this.snapshotJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ActiveSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String snapshotJson,
    required DateTime updatedAt,
  }) : snapshotJson = Value(snapshotJson),
       updatedAt = Value(updatedAt);
  static Insertable<ActiveSessionRow> custom({
    Expression<int>? id,
    Expression<String>? snapshotJson,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (snapshotJson != null) 'snapshot_json': snapshotJson,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ActiveSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? snapshotJson,
    Value<DateTime>? updatedAt,
  }) {
    return ActiveSessionsCompanion(
      id: id ?? this.id,
      snapshotJson: snapshotJson ?? this.snapshotJson,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (snapshotJson.present) {
      map['snapshot_json'] = Variable<String>(snapshotJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActiveSessionsCompanion(')
          ..write('id: $id, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $SessionDrillResultsTable sessionDrillResults =
      $SessionDrillResultsTable(this);
  late final $XpEventsTable xpEvents = $XpEventsTable(this);
  late final $ChallengeInstancesTable challengeInstances =
      $ChallengeInstancesTable(this);
  late final $AchievementUnlocksTable achievementUnlocks =
      $AchievementUnlocksTable(this);
  late final $CustomWorkoutsTable customWorkouts = $CustomWorkoutsTable(this);
  late final $CustomWorkoutItemsTable customWorkoutItems =
      $CustomWorkoutItemsTable(this);
  late final $ActiveSessionsTable activeSessions = $ActiveSessionsTable(this);
  late final Index idxWorkoutSessionsLocalDate = Index(
    'idx_workout_sessions_local_date',
    'CREATE INDEX idx_workout_sessions_local_date ON workout_sessions (local_date)',
  );
  late final Index idxWorkoutSessionsCategory = Index(
    'idx_workout_sessions_category',
    'CREATE INDEX idx_workout_sessions_category ON workout_sessions (primary_category)',
  );
  late final Index idxWorkoutSessionsStartedAt = Index(
    'idx_workout_sessions_started_at',
    'CREATE INDEX idx_workout_sessions_started_at ON workout_sessions (started_at)',
  );
  late final Index idxSessionDrillResultsSessionId = Index(
    'idx_session_drill_results_session_id',
    'CREATE INDEX idx_session_drill_results_session_id ON session_drill_results (session_id)',
  );
  late final Index idxSessionDrillResultsDrillId = Index(
    'idx_session_drill_results_drill_id',
    'CREATE INDEX idx_session_drill_results_drill_id ON session_drill_results (drill_id)',
  );
  late final Index idxSessionDrillResultsCategory = Index(
    'idx_session_drill_results_category',
    'CREATE INDEX idx_session_drill_results_category ON session_drill_results (category)',
  );
  late final Index idxXpEventsLocalDate = Index(
    'idx_xp_events_local_date',
    'CREATE INDEX idx_xp_events_local_date ON xp_events (local_date)',
  );
  late final Index idxXpEventsSource = Index(
    'idx_xp_events_source',
    'CREATE INDEX idx_xp_events_source ON xp_events (source)',
  );
  late final Index idxChallengeInstancesPeriodKey = Index(
    'idx_challenge_instances_period_key',
    'CREATE INDEX idx_challenge_instances_period_key ON challenge_instances (period_key)',
  );
  late final Index idxChallengeInstancesCompletedAt = Index(
    'idx_challenge_instances_completed_at',
    'CREATE INDEX idx_challenge_instances_completed_at ON challenge_instances (completed_at)',
  );
  late final Index idxCustomWorkoutItemsWorkoutId = Index(
    'idx_custom_workout_items_workout_id',
    'CREATE INDEX idx_custom_workout_items_workout_id ON custom_workout_items (custom_workout_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    workoutSessions,
    sessionDrillResults,
    xpEvents,
    challengeInstances,
    achievementUnlocks,
    customWorkouts,
    customWorkoutItems,
    activeSessions,
    idxWorkoutSessionsLocalDate,
    idxWorkoutSessionsCategory,
    idxWorkoutSessionsStartedAt,
    idxSessionDrillResultsSessionId,
    idxSessionDrillResultsDrillId,
    idxSessionDrillResultsCategory,
    idxXpEventsLocalDate,
    idxXpEventsSource,
    idxChallengeInstancesPeriodKey,
    idxChallengeInstancesCompletedAt,
    idxCustomWorkoutItemsWorkoutId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_drill_results', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'custom_workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('custom_workout_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      required String userId,
      required String username,
      required String avatarId,
      required String skillLevel,
      Value<String?> position,
      Value<int> weeklyGoalSessions,
      Value<String> trainingGoals,
      Value<String> weaknesses,
      Value<String> focusCategories,
      Value<String> themeMode,
      required DateTime createdAt,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<String> username,
      Value<String> avatarId,
      Value<String> skillLevel,
      Value<String?> position,
      Value<int> weeklyGoalSessions,
      Value<String> trainingGoals,
      Value<String> weaknesses,
      Value<String> focusCategories,
      Value<String> themeMode,
      Value<DateTime> createdAt,
    });

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillLevel => $composableBuilder(
    column: $table.skillLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyGoalSessions => $composableBuilder(
    column: $table.weeklyGoalSessions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainingGoals => $composableBuilder(
    column: $table.trainingGoals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weaknesses => $composableBuilder(
    column: $table.weaknesses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focusCategories => $composableBuilder(
    column: $table.focusCategories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillLevel => $composableBuilder(
    column: $table.skillLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyGoalSessions => $composableBuilder(
    column: $table.weeklyGoalSessions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainingGoals => $composableBuilder(
    column: $table.trainingGoals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weaknesses => $composableBuilder(
    column: $table.weaknesses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusCategories => $composableBuilder(
    column: $table.focusCategories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get avatarId =>
      $composableBuilder(column: $table.avatarId, builder: (column) => column);

  GeneratedColumn<String> get skillLevel => $composableBuilder(
    column: $table.skillLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get weeklyGoalSessions => $composableBuilder(
    column: $table.weeklyGoalSessions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trainingGoals => $composableBuilder(
    column: $table.trainingGoals,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weaknesses => $composableBuilder(
    column: $table.weaknesses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get focusCategories => $composableBuilder(
    column: $table.focusCategories,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> avatarId = const Value.absent(),
                Value<String> skillLevel = const Value.absent(),
                Value<String?> position = const Value.absent(),
                Value<int> weeklyGoalSessions = const Value.absent(),
                Value<String> trainingGoals = const Value.absent(),
                Value<String> weaknesses = const Value.absent(),
                Value<String> focusCategories = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                userId: userId,
                username: username,
                avatarId: avatarId,
                skillLevel: skillLevel,
                position: position,
                weeklyGoalSessions: weeklyGoalSessions,
                trainingGoals: trainingGoals,
                weaknesses: weaknesses,
                focusCategories: focusCategories,
                themeMode: themeMode,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required String username,
                required String avatarId,
                required String skillLevel,
                Value<String?> position = const Value.absent(),
                Value<int> weeklyGoalSessions = const Value.absent(),
                Value<String> trainingGoals = const Value.absent(),
                Value<String> weaknesses = const Value.absent(),
                Value<String> focusCategories = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                required DateTime createdAt,
              }) => ProfilesCompanion.insert(
                id: id,
                userId: userId,
                username: username,
                avatarId: avatarId,
                skillLevel: skillLevel,
                position: position,
                weeklyGoalSessions: weeklyGoalSessions,
                trainingGoals: trainingGoals,
                weaknesses: weaknesses,
                focusCategories: focusCategories,
                themeMode: themeMode,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$WorkoutSessionsTableCreateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      required String id,
      required String workoutId,
      required String workoutNameSnapshot,
      required String source,
      required String primaryCategory,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      required String localDate,
      required String status,
      Value<int> activeSeconds,
      Value<int> drillsPlanned,
      Value<int> drillsCompleted,
      Value<int> drillsSkipped,
      Value<int> xpEarned,
      Value<int> rowid,
    });
typedef $$WorkoutSessionsTableUpdateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<String> id,
      Value<String> workoutId,
      Value<String> workoutNameSnapshot,
      Value<String> source,
      Value<String> primaryCategory,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<String> localDate,
      Value<String> status,
      Value<int> activeSeconds,
      Value<int> drillsPlanned,
      Value<int> drillsCompleted,
      Value<int> drillsSkipped,
      Value<int> xpEarned,
      Value<int> rowid,
    });

final class $$WorkoutSessionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutSessionsTable,
          WorkoutSessionRow
        > {
  $$WorkoutSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $SessionDrillResultsTable,
    List<SessionDrillResultRow>
  >
  _sessionDrillResultsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionDrillResults,
        aliasName: 'workout_sessions__id__session_drill_results__session_id',
      );

  $$SessionDrillResultsTableProcessedTableManager get sessionDrillResultsRefs {
    final manager = $$SessionDrillResultsTableTableManager(
      $_db,
      $_db.sessionDrillResults,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionDrillResultsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutNameSnapshot => $composableBuilder(
    column: $table.workoutNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get drillsPlanned => $composableBuilder(
    column: $table.drillsPlanned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get drillsCompleted => $composableBuilder(
    column: $table.drillsCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get drillsSkipped => $composableBuilder(
    column: $table.drillsSkipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionDrillResultsRefs(
    Expression<bool> Function($$SessionDrillResultsTableFilterComposer f) f,
  ) {
    final $$SessionDrillResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionDrillResults,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionDrillResultsTableFilterComposer(
            $db: $db,
            $table: $db.sessionDrillResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutNameSnapshot => $composableBuilder(
    column: $table.workoutNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get drillsPlanned => $composableBuilder(
    column: $table.drillsPlanned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get drillsCompleted => $composableBuilder(
    column: $table.drillsCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get drillsSkipped => $composableBuilder(
    column: $table.drillsSkipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<String> get workoutNameSnapshot => $composableBuilder(
    column: $table.workoutNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get drillsPlanned => $composableBuilder(
    column: $table.drillsPlanned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get drillsCompleted => $composableBuilder(
    column: $table.drillsCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get drillsSkipped => $composableBuilder(
    column: $table.drillsSkipped,
    builder: (column) => column,
  );

  GeneratedColumn<int> get xpEarned =>
      $composableBuilder(column: $table.xpEarned, builder: (column) => column);

  Expression<T> sessionDrillResultsRefs<T extends Object>(
    Expression<T> Function($$SessionDrillResultsTableAnnotationComposer a) f,
  ) {
    final $$SessionDrillResultsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sessionDrillResults,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SessionDrillResultsTableAnnotationComposer(
                $db: $db,
                $table: $db.sessionDrillResults,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTable,
          WorkoutSessionRow,
          $$WorkoutSessionsTableFilterComposer,
          $$WorkoutSessionsTableOrderingComposer,
          $$WorkoutSessionsTableAnnotationComposer,
          $$WorkoutSessionsTableCreateCompanionBuilder,
          $$WorkoutSessionsTableUpdateCompanionBuilder,
          (WorkoutSessionRow, $$WorkoutSessionsTableReferences),
          WorkoutSessionRow,
          PrefetchHooks Function({bool sessionDrillResultsRefs})
        > {
  $$WorkoutSessionsTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workoutId = const Value.absent(),
                Value<String> workoutNameSnapshot = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> primaryCategory = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> activeSeconds = const Value.absent(),
                Value<int> drillsPlanned = const Value.absent(),
                Value<int> drillsCompleted = const Value.absent(),
                Value<int> drillsSkipped = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion(
                id: id,
                workoutId: workoutId,
                workoutNameSnapshot: workoutNameSnapshot,
                source: source,
                primaryCategory: primaryCategory,
                startedAt: startedAt,
                endedAt: endedAt,
                localDate: localDate,
                status: status,
                activeSeconds: activeSeconds,
                drillsPlanned: drillsPlanned,
                drillsCompleted: drillsCompleted,
                drillsSkipped: drillsSkipped,
                xpEarned: xpEarned,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workoutId,
                required String workoutNameSnapshot,
                required String source,
                required String primaryCategory,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required String localDate,
                required String status,
                Value<int> activeSeconds = const Value.absent(),
                Value<int> drillsPlanned = const Value.absent(),
                Value<int> drillsCompleted = const Value.absent(),
                Value<int> drillsSkipped = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion.insert(
                id: id,
                workoutId: workoutId,
                workoutNameSnapshot: workoutNameSnapshot,
                source: source,
                primaryCategory: primaryCategory,
                startedAt: startedAt,
                endedAt: endedAt,
                localDate: localDate,
                status: status,
                activeSeconds: activeSeconds,
                drillsPlanned: drillsPlanned,
                drillsCompleted: drillsCompleted,
                drillsSkipped: drillsSkipped,
                xpEarned: xpEarned,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTable, WorkoutSessionRow>(table),
                  $$WorkoutSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionDrillResultsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionDrillResultsRefs) db.sessionDrillResults,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionDrillResultsRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutSessionRow,
                      $WorkoutSessionsTable,
                      SessionDrillResultRow,
                      $SessionDrillResultsTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutSessionsTableReferences
                          ._sessionDrillResultsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).sessionDrillResultsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTable,
      WorkoutSessionRow,
      $$WorkoutSessionsTableFilterComposer,
      $$WorkoutSessionsTableOrderingComposer,
      $$WorkoutSessionsTableAnnotationComposer,
      $$WorkoutSessionsTableCreateCompanionBuilder,
      $$WorkoutSessionsTableUpdateCompanionBuilder,
      (WorkoutSessionRow, $$WorkoutSessionsTableReferences),
      WorkoutSessionRow,
      PrefetchHooks Function({bool sessionDrillResultsRefs})
    >;
typedef $$SessionDrillResultsTableCreateCompanionBuilder =
    SessionDrillResultsCompanion Function({
      Value<int> id,
      required String sessionId,
      required int orderIndex,
      required String drillId,
      required String drillNameSnapshot,
      required String category,
      required String status,
      required int plannedSets,
      Value<int?> plannedReps,
      Value<int?> plannedDurationSeconds,
      Value<int> actualSets,
      Value<int> actualRepsTotal,
      Value<int?> attemptsTotal,
      Value<int> activeSeconds,
      Value<bool> modified,
      Value<int> xpEarned,
    });
typedef $$SessionDrillResultsTableUpdateCompanionBuilder =
    SessionDrillResultsCompanion Function({
      Value<int> id,
      Value<String> sessionId,
      Value<int> orderIndex,
      Value<String> drillId,
      Value<String> drillNameSnapshot,
      Value<String> category,
      Value<String> status,
      Value<int> plannedSets,
      Value<int?> plannedReps,
      Value<int?> plannedDurationSeconds,
      Value<int> actualSets,
      Value<int> actualRepsTotal,
      Value<int?> attemptsTotal,
      Value<int> activeSeconds,
      Value<bool> modified,
      Value<int> xpEarned,
    });

final class $$SessionDrillResultsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SessionDrillResultsTable,
          SessionDrillResultRow
        > {
  $$SessionDrillResultsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('session_drill_results__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionDrillResultsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionDrillResultsTable> {
  $$SessionDrillResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drillId => $composableBuilder(
    column: $table.drillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drillNameSnapshot => $composableBuilder(
    column: $table.drillNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedSets => $composableBuilder(
    column: $table.plannedSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedReps => $composableBuilder(
    column: $table.plannedReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedDurationSeconds => $composableBuilder(
    column: $table.plannedDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualSets => $composableBuilder(
    column: $table.actualSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualRepsTotal => $composableBuilder(
    column: $table.actualRepsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptsTotal => $composableBuilder(
    column: $table.attemptsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionDrillResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionDrillResultsTable> {
  $$SessionDrillResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drillId => $composableBuilder(
    column: $table.drillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drillNameSnapshot => $composableBuilder(
    column: $table.drillNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedSets => $composableBuilder(
    column: $table.plannedSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedReps => $composableBuilder(
    column: $table.plannedReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedDurationSeconds => $composableBuilder(
    column: $table.plannedDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualSets => $composableBuilder(
    column: $table.actualSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualRepsTotal => $composableBuilder(
    column: $table.actualRepsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptsTotal => $composableBuilder(
    column: $table.attemptsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionDrillResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionDrillResultsTable> {
  $$SessionDrillResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get drillId =>
      $composableBuilder(column: $table.drillId, builder: (column) => column);

  GeneratedColumn<String> get drillNameSnapshot => $composableBuilder(
    column: $table.drillNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get plannedSets => $composableBuilder(
    column: $table.plannedSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plannedReps => $composableBuilder(
    column: $table.plannedReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plannedDurationSeconds => $composableBuilder(
    column: $table.plannedDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualSets => $composableBuilder(
    column: $table.actualSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualRepsTotal => $composableBuilder(
    column: $table.actualRepsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptsTotal => $composableBuilder(
    column: $table.attemptsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeSeconds => $composableBuilder(
    column: $table.activeSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<int> get xpEarned =>
      $composableBuilder(column: $table.xpEarned, builder: (column) => column);

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionDrillResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionDrillResultsTable,
          SessionDrillResultRow,
          $$SessionDrillResultsTableFilterComposer,
          $$SessionDrillResultsTableOrderingComposer,
          $$SessionDrillResultsTableAnnotationComposer,
          $$SessionDrillResultsTableCreateCompanionBuilder,
          $$SessionDrillResultsTableUpdateCompanionBuilder,
          (SessionDrillResultRow, $$SessionDrillResultsTableReferences),
          SessionDrillResultRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SessionDrillResultsTableTableManager(
    _$AppDatabase db,
    $SessionDrillResultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionDrillResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionDrillResultsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SessionDrillResultsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> drillId = const Value.absent(),
                Value<String> drillNameSnapshot = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> plannedSets = const Value.absent(),
                Value<int?> plannedReps = const Value.absent(),
                Value<int?> plannedDurationSeconds = const Value.absent(),
                Value<int> actualSets = const Value.absent(),
                Value<int> actualRepsTotal = const Value.absent(),
                Value<int?> attemptsTotal = const Value.absent(),
                Value<int> activeSeconds = const Value.absent(),
                Value<bool> modified = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
              }) => SessionDrillResultsCompanion(
                id: id,
                sessionId: sessionId,
                orderIndex: orderIndex,
                drillId: drillId,
                drillNameSnapshot: drillNameSnapshot,
                category: category,
                status: status,
                plannedSets: plannedSets,
                plannedReps: plannedReps,
                plannedDurationSeconds: plannedDurationSeconds,
                actualSets: actualSets,
                actualRepsTotal: actualRepsTotal,
                attemptsTotal: attemptsTotal,
                activeSeconds: activeSeconds,
                modified: modified,
                xpEarned: xpEarned,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sessionId,
                required int orderIndex,
                required String drillId,
                required String drillNameSnapshot,
                required String category,
                required String status,
                required int plannedSets,
                Value<int?> plannedReps = const Value.absent(),
                Value<int?> plannedDurationSeconds = const Value.absent(),
                Value<int> actualSets = const Value.absent(),
                Value<int> actualRepsTotal = const Value.absent(),
                Value<int?> attemptsTotal = const Value.absent(),
                Value<int> activeSeconds = const Value.absent(),
                Value<bool> modified = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
              }) => SessionDrillResultsCompanion.insert(
                id: id,
                sessionId: sessionId,
                orderIndex: orderIndex,
                drillId: drillId,
                drillNameSnapshot: drillNameSnapshot,
                category: category,
                status: status,
                plannedSets: plannedSets,
                plannedReps: plannedReps,
                plannedDurationSeconds: plannedDurationSeconds,
                actualSets: actualSets,
                actualRepsTotal: actualRepsTotal,
                attemptsTotal: attemptsTotal,
                activeSeconds: activeSeconds,
                modified: modified,
                xpEarned: xpEarned,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionDrillResultsTable, SessionDrillResultRow>(
                    table,
                  ),
                  $$SessionDrillResultsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$SessionDrillResultsTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$SessionDrillResultsTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionDrillResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionDrillResultsTable,
      SessionDrillResultRow,
      $$SessionDrillResultsTableFilterComposer,
      $$SessionDrillResultsTableOrderingComposer,
      $$SessionDrillResultsTableAnnotationComposer,
      $$SessionDrillResultsTableCreateCompanionBuilder,
      $$SessionDrillResultsTableUpdateCompanionBuilder,
      (SessionDrillResultRow, $$SessionDrillResultsTableReferences),
      SessionDrillResultRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$XpEventsTableCreateCompanionBuilder =
    XpEventsCompanion Function({
      Value<int> id,
      required String source,
      required String sourceRef,
      required int amount,
      required String localDate,
      required DateTime createdAt,
    });
typedef $$XpEventsTableUpdateCompanionBuilder =
    XpEventsCompanion Function({
      Value<int> id,
      Value<String> source,
      Value<String> sourceRef,
      Value<int> amount,
      Value<String> localDate,
      Value<DateTime> createdAt,
    });

class $$XpEventsTableFilterComposer
    extends Composer<_$AppDatabase, $XpEventsTable> {
  $$XpEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$XpEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $XpEventsTable> {
  $$XpEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$XpEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $XpEventsTable> {
  $$XpEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$XpEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $XpEventsTable,
          XpEventRow,
          $$XpEventsTableFilterComposer,
          $$XpEventsTableOrderingComposer,
          $$XpEventsTableAnnotationComposer,
          $$XpEventsTableCreateCompanionBuilder,
          $$XpEventsTableUpdateCompanionBuilder,
          (
            XpEventRow,
            BaseReferences<_$AppDatabase, $XpEventsTable, XpEventRow>,
          ),
          XpEventRow,
          PrefetchHooks Function()
        > {
  $$XpEventsTableTableManager(_$AppDatabase db, $XpEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$XpEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$XpEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$XpEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> sourceRef = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => XpEventsCompanion(
                id: id,
                source: source,
                sourceRef: sourceRef,
                amount: amount,
                localDate: localDate,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String source,
                required String sourceRef,
                required int amount,
                required String localDate,
                required DateTime createdAt,
              }) => XpEventsCompanion.insert(
                id: id,
                source: source,
                sourceRef: sourceRef,
                amount: amount,
                localDate: localDate,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$XpEventsTable, XpEventRow>(table),
                  BaseReferences<_$AppDatabase, $XpEventsTable, XpEventRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$XpEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $XpEventsTable,
      XpEventRow,
      $$XpEventsTableFilterComposer,
      $$XpEventsTableOrderingComposer,
      $$XpEventsTableAnnotationComposer,
      $$XpEventsTableCreateCompanionBuilder,
      $$XpEventsTableUpdateCompanionBuilder,
      (XpEventRow, BaseReferences<_$AppDatabase, $XpEventsTable, XpEventRow>),
      XpEventRow,
      PrefetchHooks Function()
    >;
typedef $$ChallengeInstancesTableCreateCompanionBuilder =
    ChallengeInstancesCompanion Function({
      required String id,
      required String templateId,
      required String period,
      required String periodKey,
      required String startDate,
      required String endDate,
      required String metric,
      Value<String?> category,
      required int target,
      required int rewardXp,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$ChallengeInstancesTableUpdateCompanionBuilder =
    ChallengeInstancesCompanion Function({
      Value<String> id,
      Value<String> templateId,
      Value<String> period,
      Value<String> periodKey,
      Value<String> startDate,
      Value<String> endDate,
      Value<String> metric,
      Value<String?> category,
      Value<int> target,
      Value<int> rewardXp,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$ChallengeInstancesTableFilterComposer
    extends Composer<_$AppDatabase, $ChallengeInstancesTable> {
  $$ChallengeInstancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodKey => $composableBuilder(
    column: $table.periodKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rewardXp => $composableBuilder(
    column: $table.rewardXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChallengeInstancesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChallengeInstancesTable> {
  $$ChallengeInstancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodKey => $composableBuilder(
    column: $table.periodKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardXp => $composableBuilder(
    column: $table.rewardXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChallengeInstancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChallengeInstancesTable> {
  $$ChallengeInstancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<String> get periodKey =>
      $composableBuilder(column: $table.periodKey, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get metric =>
      $composableBuilder(column: $table.metric, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get rewardXp =>
      $composableBuilder(column: $table.rewardXp, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$ChallengeInstancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChallengeInstancesTable,
          ChallengeInstanceRow,
          $$ChallengeInstancesTableFilterComposer,
          $$ChallengeInstancesTableOrderingComposer,
          $$ChallengeInstancesTableAnnotationComposer,
          $$ChallengeInstancesTableCreateCompanionBuilder,
          $$ChallengeInstancesTableUpdateCompanionBuilder,
          (
            ChallengeInstanceRow,
            BaseReferences<
              _$AppDatabase,
              $ChallengeInstancesTable,
              ChallengeInstanceRow
            >,
          ),
          ChallengeInstanceRow,
          PrefetchHooks Function()
        > {
  $$ChallengeInstancesTableTableManager(
    _$AppDatabase db,
    $ChallengeInstancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallengeInstancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallengeInstancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallengeInstancesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> period = const Value.absent(),
                Value<String> periodKey = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<String> metric = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<int> rewardXp = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChallengeInstancesCompanion(
                id: id,
                templateId: templateId,
                period: period,
                periodKey: periodKey,
                startDate: startDate,
                endDate: endDate,
                metric: metric,
                category: category,
                target: target,
                rewardXp: rewardXp,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String templateId,
                required String period,
                required String periodKey,
                required String startDate,
                required String endDate,
                required String metric,
                Value<String?> category = const Value.absent(),
                required int target,
                required int rewardXp,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChallengeInstancesCompanion.insert(
                id: id,
                templateId: templateId,
                period: period,
                periodKey: periodKey,
                startDate: startDate,
                endDate: endDate,
                metric: metric,
                category: category,
                target: target,
                rewardXp: rewardXp,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChallengeInstancesTable, ChallengeInstanceRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ChallengeInstancesTable,
                    ChallengeInstanceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChallengeInstancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChallengeInstancesTable,
      ChallengeInstanceRow,
      $$ChallengeInstancesTableFilterComposer,
      $$ChallengeInstancesTableOrderingComposer,
      $$ChallengeInstancesTableAnnotationComposer,
      $$ChallengeInstancesTableCreateCompanionBuilder,
      $$ChallengeInstancesTableUpdateCompanionBuilder,
      (
        ChallengeInstanceRow,
        BaseReferences<
          _$AppDatabase,
          $ChallengeInstancesTable,
          ChallengeInstanceRow
        >,
      ),
      ChallengeInstanceRow,
      PrefetchHooks Function()
    >;
typedef $$AchievementUnlocksTableCreateCompanionBuilder =
    AchievementUnlocksCompanion Function({
      required String achievementId,
      required DateTime unlockedAt,
      Value<String?> sessionId,
      Value<int> rowid,
    });
typedef $$AchievementUnlocksTableUpdateCompanionBuilder =
    AchievementUnlocksCompanion Function({
      Value<String> achievementId,
      Value<DateTime> unlockedAt,
      Value<String?> sessionId,
      Value<int> rowid,
    });

class $$AchievementUnlocksTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTable> {
  $$AchievementUnlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementUnlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTable> {
  $$AchievementUnlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementUnlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementUnlocksTable> {
  $$AchievementUnlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);
}

class $$AchievementUnlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementUnlocksTable,
          AchievementUnlockRow,
          $$AchievementUnlocksTableFilterComposer,
          $$AchievementUnlocksTableOrderingComposer,
          $$AchievementUnlocksTableAnnotationComposer,
          $$AchievementUnlocksTableCreateCompanionBuilder,
          $$AchievementUnlocksTableUpdateCompanionBuilder,
          (
            AchievementUnlockRow,
            BaseReferences<
              _$AppDatabase,
              $AchievementUnlocksTable,
              AchievementUnlockRow
            >,
          ),
          AchievementUnlockRow,
          PrefetchHooks Function()
        > {
  $$AchievementUnlocksTableTableManager(
    _$AppDatabase db,
    $AchievementUnlocksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementUnlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementUnlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementUnlocksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<DateTime> unlockedAt = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementUnlocksCompanion(
                achievementId: achievementId,
                unlockedAt: unlockedAt,
                sessionId: sessionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                required DateTime unlockedAt,
                Value<String?> sessionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementUnlocksCompanion.insert(
                achievementId: achievementId,
                unlockedAt: unlockedAt,
                sessionId: sessionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchievementUnlocksTable, AchievementUnlockRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AchievementUnlocksTable,
                    AchievementUnlockRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementUnlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementUnlocksTable,
      AchievementUnlockRow,
      $$AchievementUnlocksTableFilterComposer,
      $$AchievementUnlocksTableOrderingComposer,
      $$AchievementUnlocksTableAnnotationComposer,
      $$AchievementUnlocksTableCreateCompanionBuilder,
      $$AchievementUnlocksTableUpdateCompanionBuilder,
      (
        AchievementUnlockRow,
        BaseReferences<
          _$AppDatabase,
          $AchievementUnlocksTable,
          AchievementUnlockRow
        >,
      ),
      AchievementUnlockRow,
      PrefetchHooks Function()
    >;
typedef $$CustomWorkoutsTableCreateCompanionBuilder =
    CustomWorkoutsCompanion Function({
      required String id,
      required String name,
      Value<String> description,
      required String primaryCategory,
      Value<String> difficulty,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CustomWorkoutsTableUpdateCompanionBuilder =
    CustomWorkoutsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String> primaryCategory,
      Value<String> difficulty,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CustomWorkoutsTableReferences
    extends
        BaseReferences<_$AppDatabase, $CustomWorkoutsTable, CustomWorkoutRow> {
  $$CustomWorkoutsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $CustomWorkoutItemsTable,
    List<CustomWorkoutItemRow>
  >
  _customWorkoutItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.customWorkoutItems,
        aliasName:
            'custom_workouts__id__custom_workout_items__custom_workout_id',
      );

  $$CustomWorkoutItemsTableProcessedTableManager get customWorkoutItemsRefs {
    final manager =
        $$CustomWorkoutItemsTableTableManager(
          $_db,
          $_db.customWorkoutItems,
        ).filter(
          (f) => f.customWorkoutId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _customWorkoutItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomWorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomWorkoutsTable> {
  $$CustomWorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> customWorkoutItemsRefs(
    Expression<bool> Function($$CustomWorkoutItemsTableFilterComposer f) f,
  ) {
    final $$CustomWorkoutItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customWorkoutItems,
      getReferencedColumn: (t) => t.customWorkoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomWorkoutItemsTableFilterComposer(
            $db: $db,
            $table: $db.customWorkoutItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomWorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomWorkoutsTable> {
  $$CustomWorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomWorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomWorkoutsTable> {
  $$CustomWorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryCategory => $composableBuilder(
    column: $table.primaryCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> customWorkoutItemsRefs<T extends Object>(
    Expression<T> Function($$CustomWorkoutItemsTableAnnotationComposer a) f,
  ) {
    final $$CustomWorkoutItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.customWorkoutItems,
          getReferencedColumn: (t) => t.customWorkoutId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CustomWorkoutItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.customWorkoutItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CustomWorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomWorkoutsTable,
          CustomWorkoutRow,
          $$CustomWorkoutsTableFilterComposer,
          $$CustomWorkoutsTableOrderingComposer,
          $$CustomWorkoutsTableAnnotationComposer,
          $$CustomWorkoutsTableCreateCompanionBuilder,
          $$CustomWorkoutsTableUpdateCompanionBuilder,
          (CustomWorkoutRow, $$CustomWorkoutsTableReferences),
          CustomWorkoutRow,
          PrefetchHooks Function({bool customWorkoutItemsRefs})
        > {
  $$CustomWorkoutsTableTableManager(
    _$AppDatabase db,
    $CustomWorkoutsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomWorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomWorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomWorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> primaryCategory = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomWorkoutsCompanion(
                id: id,
                name: name,
                description: description,
                primaryCategory: primaryCategory,
                difficulty: difficulty,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> description = const Value.absent(),
                required String primaryCategory,
                Value<String> difficulty = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomWorkoutsCompanion.insert(
                id: id,
                name: name,
                description: description,
                primaryCategory: primaryCategory,
                difficulty: difficulty,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomWorkoutsTable, CustomWorkoutRow>(table),
                  $$CustomWorkoutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customWorkoutItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (customWorkoutItemsRefs) db.customWorkoutItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (customWorkoutItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      CustomWorkoutRow,
                      $CustomWorkoutsTable,
                      CustomWorkoutItemRow,
                      $CustomWorkoutItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CustomWorkoutsTableReferences
                          ._customWorkoutItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomWorkoutsTableReferences(
                            db,
                            table,
                            p0,
                          ).customWorkoutItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'custom_workout_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CustomWorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomWorkoutsTable,
      CustomWorkoutRow,
      $$CustomWorkoutsTableFilterComposer,
      $$CustomWorkoutsTableOrderingComposer,
      $$CustomWorkoutsTableAnnotationComposer,
      $$CustomWorkoutsTableCreateCompanionBuilder,
      $$CustomWorkoutsTableUpdateCompanionBuilder,
      (CustomWorkoutRow, $$CustomWorkoutsTableReferences),
      CustomWorkoutRow,
      PrefetchHooks Function({bool customWorkoutItemsRefs})
    >;
typedef $$CustomWorkoutItemsTableCreateCompanionBuilder =
    CustomWorkoutItemsCompanion Function({
      Value<int> id,
      required String customWorkoutId,
      required int orderIndex,
      required String drillId,
      required int sets,
      Value<int?> reps,
      Value<int?> durationSeconds,
      Value<int> restAfterSeconds,
      Value<int> restBetweenSetsSeconds,
    });
typedef $$CustomWorkoutItemsTableUpdateCompanionBuilder =
    CustomWorkoutItemsCompanion Function({
      Value<int> id,
      Value<String> customWorkoutId,
      Value<int> orderIndex,
      Value<String> drillId,
      Value<int> sets,
      Value<int?> reps,
      Value<int?> durationSeconds,
      Value<int> restAfterSeconds,
      Value<int> restBetweenSetsSeconds,
    });

final class $$CustomWorkoutItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CustomWorkoutItemsTable,
          CustomWorkoutItemRow
        > {
  $$CustomWorkoutItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CustomWorkoutsTable _customWorkoutIdTable(_$AppDatabase db) =>
      db.customWorkouts.createAlias(
        'custom_workout_items__custom_workout_id__custom_workouts__id',
      );

  $$CustomWorkoutsTableProcessedTableManager get customWorkoutId {
    final $_column = $_itemColumn<String>('custom_workout_id')!;

    final manager = $$CustomWorkoutsTableTableManager(
      $_db,
      $_db.customWorkouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customWorkoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CustomWorkoutItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomWorkoutItemsTable> {
  $$CustomWorkoutItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drillId => $composableBuilder(
    column: $table.drillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restAfterSeconds => $composableBuilder(
    column: $table.restAfterSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restBetweenSetsSeconds => $composableBuilder(
    column: $table.restBetweenSetsSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$CustomWorkoutsTableFilterComposer get customWorkoutId {
    final $$CustomWorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customWorkoutId,
      referencedTable: $db.customWorkouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomWorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.customWorkouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomWorkoutItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomWorkoutItemsTable> {
  $$CustomWorkoutItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drillId => $composableBuilder(
    column: $table.drillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restAfterSeconds => $composableBuilder(
    column: $table.restAfterSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restBetweenSetsSeconds => $composableBuilder(
    column: $table.restBetweenSetsSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$CustomWorkoutsTableOrderingComposer get customWorkoutId {
    final $$CustomWorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customWorkoutId,
      referencedTable: $db.customWorkouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomWorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.customWorkouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomWorkoutItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomWorkoutItemsTable> {
  $$CustomWorkoutItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get drillId =>
      $composableBuilder(column: $table.drillId, builder: (column) => column);

  GeneratedColumn<int> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restAfterSeconds => $composableBuilder(
    column: $table.restAfterSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restBetweenSetsSeconds => $composableBuilder(
    column: $table.restBetweenSetsSeconds,
    builder: (column) => column,
  );

  $$CustomWorkoutsTableAnnotationComposer get customWorkoutId {
    final $$CustomWorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customWorkoutId,
      referencedTable: $db.customWorkouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomWorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.customWorkouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomWorkoutItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomWorkoutItemsTable,
          CustomWorkoutItemRow,
          $$CustomWorkoutItemsTableFilterComposer,
          $$CustomWorkoutItemsTableOrderingComposer,
          $$CustomWorkoutItemsTableAnnotationComposer,
          $$CustomWorkoutItemsTableCreateCompanionBuilder,
          $$CustomWorkoutItemsTableUpdateCompanionBuilder,
          (CustomWorkoutItemRow, $$CustomWorkoutItemsTableReferences),
          CustomWorkoutItemRow,
          PrefetchHooks Function({bool customWorkoutId})
        > {
  $$CustomWorkoutItemsTableTableManager(
    _$AppDatabase db,
    $CustomWorkoutItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomWorkoutItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomWorkoutItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomWorkoutItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> customWorkoutId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> drillId = const Value.absent(),
                Value<int> sets = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<int> restAfterSeconds = const Value.absent(),
                Value<int> restBetweenSetsSeconds = const Value.absent(),
              }) => CustomWorkoutItemsCompanion(
                id: id,
                customWorkoutId: customWorkoutId,
                orderIndex: orderIndex,
                drillId: drillId,
                sets: sets,
                reps: reps,
                durationSeconds: durationSeconds,
                restAfterSeconds: restAfterSeconds,
                restBetweenSetsSeconds: restBetweenSetsSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String customWorkoutId,
                required int orderIndex,
                required String drillId,
                required int sets,
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<int> restAfterSeconds = const Value.absent(),
                Value<int> restBetweenSetsSeconds = const Value.absent(),
              }) => CustomWorkoutItemsCompanion.insert(
                id: id,
                customWorkoutId: customWorkoutId,
                orderIndex: orderIndex,
                drillId: drillId,
                sets: sets,
                reps: reps,
                durationSeconds: durationSeconds,
                restAfterSeconds: restAfterSeconds,
                restBetweenSetsSeconds: restBetweenSetsSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomWorkoutItemsTable, CustomWorkoutItemRow>(
                    table,
                  ),
                  $$CustomWorkoutItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customWorkoutId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (customWorkoutId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.customWorkoutId,
                                referencedTable:
                                    $$CustomWorkoutItemsTableReferences
                                        ._customWorkoutIdTable(db),
                                referencedColumn:
                                    $$CustomWorkoutItemsTableReferences
                                        ._customWorkoutIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CustomWorkoutItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomWorkoutItemsTable,
      CustomWorkoutItemRow,
      $$CustomWorkoutItemsTableFilterComposer,
      $$CustomWorkoutItemsTableOrderingComposer,
      $$CustomWorkoutItemsTableAnnotationComposer,
      $$CustomWorkoutItemsTableCreateCompanionBuilder,
      $$CustomWorkoutItemsTableUpdateCompanionBuilder,
      (CustomWorkoutItemRow, $$CustomWorkoutItemsTableReferences),
      CustomWorkoutItemRow,
      PrefetchHooks Function({bool customWorkoutId})
    >;
typedef $$ActiveSessionsTableCreateCompanionBuilder =
    ActiveSessionsCompanion Function({
      Value<int> id,
      required String snapshotJson,
      required DateTime updatedAt,
    });
typedef $$ActiveSessionsTableUpdateCompanionBuilder =
    ActiveSessionsCompanion Function({
      Value<int> id,
      Value<String> snapshotJson,
      Value<DateTime> updatedAt,
    });

class $$ActiveSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ActiveSessionsTable> {
  $$ActiveSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActiveSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActiveSessionsTable> {
  $$ActiveSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActiveSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActiveSessionsTable> {
  $$ActiveSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ActiveSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActiveSessionsTable,
          ActiveSessionRow,
          $$ActiveSessionsTableFilterComposer,
          $$ActiveSessionsTableOrderingComposer,
          $$ActiveSessionsTableAnnotationComposer,
          $$ActiveSessionsTableCreateCompanionBuilder,
          $$ActiveSessionsTableUpdateCompanionBuilder,
          (
            ActiveSessionRow,
            BaseReferences<
              _$AppDatabase,
              $ActiveSessionsTable,
              ActiveSessionRow
            >,
          ),
          ActiveSessionRow,
          PrefetchHooks Function()
        > {
  $$ActiveSessionsTableTableManager(
    _$AppDatabase db,
    $ActiveSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActiveSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActiveSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActiveSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> snapshotJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ActiveSessionsCompanion(
                id: id,
                snapshotJson: snapshotJson,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String snapshotJson,
                required DateTime updatedAt,
              }) => ActiveSessionsCompanion.insert(
                id: id,
                snapshotJson: snapshotJson,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActiveSessionsTable, ActiveSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ActiveSessionsTable,
                    ActiveSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActiveSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActiveSessionsTable,
      ActiveSessionRow,
      $$ActiveSessionsTableFilterComposer,
      $$ActiveSessionsTableOrderingComposer,
      $$ActiveSessionsTableAnnotationComposer,
      $$ActiveSessionsTableCreateCompanionBuilder,
      $$ActiveSessionsTableUpdateCompanionBuilder,
      (
        ActiveSessionRow,
        BaseReferences<_$AppDatabase, $ActiveSessionsTable, ActiveSessionRow>,
      ),
      ActiveSessionRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(_db, _db.workoutSessions);
  $$SessionDrillResultsTableTableManager get sessionDrillResults =>
      $$SessionDrillResultsTableTableManager(_db, _db.sessionDrillResults);
  $$XpEventsTableTableManager get xpEvents =>
      $$XpEventsTableTableManager(_db, _db.xpEvents);
  $$ChallengeInstancesTableTableManager get challengeInstances =>
      $$ChallengeInstancesTableTableManager(_db, _db.challengeInstances);
  $$AchievementUnlocksTableTableManager get achievementUnlocks =>
      $$AchievementUnlocksTableTableManager(_db, _db.achievementUnlocks);
  $$CustomWorkoutsTableTableManager get customWorkouts =>
      $$CustomWorkoutsTableTableManager(_db, _db.customWorkouts);
  $$CustomWorkoutItemsTableTableManager get customWorkoutItems =>
      $$CustomWorkoutItemsTableTableManager(_db, _db.customWorkoutItems);
  $$ActiveSessionsTableTableManager get activeSessions =>
      $$ActiveSessionsTableTableManager(_db, _db.activeSessions);
}

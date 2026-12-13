import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:bankai_basketball/data/repositories/drill_repository.dart';
import 'package:bankai_basketball/domain/models/drill.dart';

/// Parsed workout item entry from `assets/content/workouts.json`.
class WorkoutTemplateItemContent {
  const WorkoutTemplateItemContent({
    required this.drillId,
    required this.sets,
    this.reps,
    this.durationSeconds,
    this.restAfterSeconds = 45,
    this.restBetweenSetsSeconds = 30,
  });

  final String drillId;
  final int sets;
  final int? reps;
  final int? durationSeconds;
  final int restAfterSeconds;
  final int restBetweenSetsSeconds;

  factory WorkoutTemplateItemContent.fromJson(Map<String, dynamic> json) {
    return WorkoutTemplateItemContent(
      drillId: json['drillId'] as String,
      sets: json['sets'] as int? ?? 3,
      reps: json['reps'] as int?,
      durationSeconds: json['durationSeconds'] as int?,
      restAfterSeconds: json['restAfterSeconds'] as int? ?? 45,
      restBetweenSetsSeconds: json['restBetweenSetsSeconds'] as int? ?? 30,
    );
  }
}

/// Parsed workout template entry from `assets/content/workouts.json`.
class WorkoutTemplateContent {
  const WorkoutTemplateContent({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryCategory,
    required this.difficulty,
    required this.items,
    this.goals = const [],
  });

  final String id;
  final String name;
  final String description;
  final String primaryCategory;
  final String difficulty;
  final List<WorkoutTemplateItemContent> items;
  final List<String> goals;

  factory WorkoutTemplateContent.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return WorkoutTemplateContent(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      primaryCategory: json['primaryCategory'] as String,
      difficulty: json['difficulty'] as String? ?? 'intermediate',
      items: rawItems
          .map(
            (item) => WorkoutTemplateItemContent.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      goals:
          (json['goals'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
    );
  }
}

/// Parsed challenge template entry from `assets/content/challenge_templates.json`.
class ChallengeTemplateContent {
  const ChallengeTemplateContent({
    required this.id,
    required this.title,
    required this.description,
    required this.period,
    required this.metric,
    this.category,
    required this.target,
    required this.rewardXp,
  });

  final String id;
  final String title;
  final String description;
  final String period;
  final String metric;
  final String? category;
  final int target;
  final int rewardXp;

  factory ChallengeTemplateContent.fromJson(Map<String, dynamic> json) {
    return ChallengeTemplateContent(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      period: json['period'] as String,
      metric: json['metric'] as String,
      category: json['category'] as String?,
      target: json['target'] as int,
      rewardXp: json['rewardXp'] as int,
    );
  }
}

/// Parsed achievement definition from `assets/content/achievements.json`.
class AchievementContent {
  const AchievementContent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.rewardXp = 0,
    this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final int rewardXp;
  final String? icon;

  factory AchievementContent.fromJson(Map<String, dynamic> json) {
    return AchievementContent(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'milestone',
      rewardXp: json['rewardXp'] as int? ?? 0,
      icon: json['icon'] as String?,
    );
  }
}

/// Unified repository for loading static JSON content assets
/// (drills, workouts, challenge templates, and achievements).
class ContentRepository {
  ContentRepository({
    AssetBundle? assetBundle,
    DrillRepository? drillRepository,
  }) : _assetBundle = assetBundle ?? rootBundle,
       _drillRepository =
           drillRepository ?? DrillRepository(assetBundle: assetBundle);

  final AssetBundle _assetBundle;
  final DrillRepository _drillRepository;

  List<WorkoutTemplateContent>? _cachedWorkouts;
  List<ChallengeTemplateContent>? _cachedChallengeTemplates;
  List<AchievementContent>? _cachedAchievements;

  /// Loads all drills via [DrillRepository].
  Future<List<Drill>> loadDrills() => _drillRepository.loadDrills();

  /// Loads preset workout templates from `assets/content/workouts.json`.
  Future<List<WorkoutTemplateContent>> loadWorkouts() async {
    if (_cachedWorkouts != null) return _cachedWorkouts!;
    final parsed = await _loadJsonList(
      'assets/content/workouts.json',
      WorkoutTemplateContent.fromJson,
    );
    _cachedWorkouts = parsed;
    return parsed;
  }

  /// Loads challenge templates from `assets/content/challenge_templates.json`.
  Future<List<ChallengeTemplateContent>> loadChallengeTemplates() async {
    if (_cachedChallengeTemplates != null) return _cachedChallengeTemplates!;
    final parsed = await _loadJsonList(
      'assets/content/challenge_templates.json',
      ChallengeTemplateContent.fromJson,
    );
    _cachedChallengeTemplates = parsed;
    return parsed;
  }

  /// Loads achievement definitions from `assets/content/achievements.json`.
  Future<List<AchievementContent>> loadAchievements() async {
    if (_cachedAchievements != null) return _cachedAchievements!;
    final parsed = await _loadJsonList(
      'assets/content/achievements.json',
      AchievementContent.fromJson,
    );
    _cachedAchievements = parsed;
    return parsed;
  }

  Future<List<T>> _loadJsonList<T>(
    String assetPath,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final raw = await _assetBundle.loadString(assetPath);
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

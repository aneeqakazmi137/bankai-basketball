/// Immutable domain model representing a basketball training drill.
///
/// Follows PRD section 13.2 and AGENTS.md section 4 rule 5.
class Drill {
  const Drill({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.difficulty,
    required this.type,
    this.tracking = 'none',
    this.durationSeconds,
    this.sets = 3,
    this.reps,
    this.restSeconds = 30,
    this.secondsPerRep = 4,
    this.equipment = const ['ball'],
    this.solo = true,
    this.instructions = const [],
    this.coachingTips = const [],
    this.safety = const [],
    this.goals = const [],
    this.tags = const [],
    this.image,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String difficulty; // beginner, intermediate, advanced
  final String type; // timed, reps
  final String tracking; // none, reps, makes
  final int? durationSeconds;
  final int sets;
  final int? reps;
  final int restSeconds;
  final int? secondsPerRep;
  final List<String> equipment;
  final bool solo;
  final List<String> instructions;
  final List<String> coachingTips;
  final List<String> safety;
  final List<String> goals;
  final List<String> tags;
  final String? image;

  /// Computed estimated duration in seconds per PRD section 13.2.
  int get estimatedDurationSeconds {
    if (type == 'timed') {
      final work = sets * (durationSeconds ?? 30);
      final rest = (sets - 1) * restSeconds;
      return work + rest;
    } else {
      final perRep = secondsPerRep ?? 4;
      final targetReps = reps ?? 10;
      final work = sets * targetReps * perRep;
      final rest = (sets - 1) * restSeconds;
      return work + rest;
    }
  }

  /// Estimated duration in minutes (rounded up to nearest whole minute).
  int get estimatedMinutes {
    final mins = (estimatedDurationSeconds / 60).ceil();
    return mins < 1 ? 1 : mins;
  }

  /// Formatted duration label (e.g. "3 Min" or "45 Sec").
  String get formattedDuration {
    final secs = estimatedDurationSeconds;
    if (secs < 60) return '$secs Sec';
    return '$estimatedMinutes Min';
  }

  /// Formatted target label (e.g. "3 sets × 30s" or "4 sets × 10 reps").
  String get formattedTarget {
    if (type == 'timed') {
      return '$sets sets × ${durationSeconds ?? 30}s';
    } else {
      return '$sets sets × ${reps ?? 10} reps';
    }
  }

  Drill copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? difficulty,
    String? type,
    String? tracking,
    int? durationSeconds,
    int? sets,
    int? reps,
    int? restSeconds,
    int? secondsPerRep,
    List<String>? equipment,
    bool? solo,
    List<String>? instructions,
    List<String>? coachingTips,
    List<String>? safety,
    List<String>? goals,
    List<String>? tags,
    String? image,
  }) {
    return Drill(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      difficulty: difficulty ?? this.difficulty,
      type: type ?? this.type,
      tracking: tracking ?? this.tracking,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      secondsPerRep: secondsPerRep ?? this.secondsPerRep,
      equipment: equipment ?? this.equipment,
      solo: solo ?? this.solo,
      instructions: instructions ?? this.instructions,
      coachingTips: coachingTips ?? this.coachingTips,
      safety: safety ?? this.safety,
      goals: goals ?? this.goals,
      tags: tags ?? this.tags,
      image: image ?? this.image,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'difficulty': difficulty,
      'type': type,
      'tracking': tracking,
      'durationSeconds': durationSeconds,
      'sets': sets,
      'reps': reps,
      'restSeconds': restSeconds,
      'secondsPerRep': secondsPerRep,
      'equipment': equipment,
      'solo': solo,
      'instructions': instructions,
      'coachingTips': coachingTips,
      'safety': safety,
      'goals': goals,
      'tags': tags,
      'image': image,
    };
  }

  factory Drill.fromJson(Map<String, dynamic> json) {
    return Drill(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      difficulty: json['difficulty'] as String,
      type: json['type'] as String,
      tracking: json['tracking'] as String? ?? 'none',
      durationSeconds: json['durationSeconds'] as int?,
      sets: json['sets'] as int? ?? 3,
      reps: json['reps'] as int?,
      restSeconds: json['restSeconds'] as int? ?? 30,
      secondsPerRep: json['secondsPerRep'] as int? ?? 4,
      equipment:
          (json['equipment'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['ball'],
      solo: json['solo'] as bool? ?? true,
      instructions:
          (json['instructions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      coachingTips:
          (json['coachingTips'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      safety:
          (json['safety'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      goals:
          (json['goals'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      image: json['image'] as String?,
    );
  }
}

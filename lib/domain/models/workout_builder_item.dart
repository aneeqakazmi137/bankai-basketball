import 'package:bankai_basketball/domain/models/drill.dart';

/// Item in the custom workout builder representing an ordered drill with configurable sets and reps.
///
/// Follows PRD section 13.6 and AGENTS.md section 4.
class WorkoutBuilderItem {
  const WorkoutBuilderItem({
    required this.drill,
    required this.sets,
    this.reps,
    this.durationSeconds,
    this.restAfterSeconds = 45,
  });

  final Drill drill;
  final int sets;
  final int? reps;
  final int? durationSeconds;
  final int restAfterSeconds;

  /// Creates a builder item from a drill using its defaults.
  factory WorkoutBuilderItem.fromDrill(Drill drill) {
    return WorkoutBuilderItem(
      drill: drill,
      sets: drill.sets,
      reps: drill.reps,
      durationSeconds: drill.durationSeconds,
      restAfterSeconds: drill.restSeconds,
    );
  }

  /// Estimated duration for this configured item in seconds.
  int get estimatedDurationSeconds {
    if (drill.type == 'timed') {
      final work = sets * (durationSeconds ?? drill.durationSeconds ?? 30);
      final rest = (sets - 1) * drill.restSeconds + restAfterSeconds;
      return work + rest;
    } else {
      final perRep = drill.secondsPerRep ?? 4;
      final targetReps = reps ?? drill.reps ?? 10;
      final work = sets * targetReps * perRep;
      final rest = (sets - 1) * drill.restSeconds + restAfterSeconds;
      return work + rest;
    }
  }

  WorkoutBuilderItem copyWith({
    Drill? drill,
    int? sets,
    int? reps,
    int? durationSeconds,
    int? restAfterSeconds,
  }) {
    return WorkoutBuilderItem(
      drill: drill ?? this.drill,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      restAfterSeconds: restAfterSeconds ?? this.restAfterSeconds,
    );
  }
}

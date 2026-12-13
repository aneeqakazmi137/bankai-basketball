import 'package:bankai_basketball/domain/models/drill.dart';

/// An individual drill step within a workout.
///
/// Follows PRD section 13.6 and AGENTS.md conventions.
class WorkoutItem {
  const WorkoutItem({
    required this.drill,
    required this.sets,
    this.reps,
    this.durationSeconds,
    this.restAfterSeconds = 45,
    this.restBetweenSetsSeconds = 30,
  });

  final Drill drill;
  final int sets;
  final int? reps;
  final int? durationSeconds;
  final int restAfterSeconds;
  final int restBetweenSetsSeconds;

  int get effectiveDurationSeconds =>
      durationSeconds ?? drill.durationSeconds ?? 30;

  int get effectiveReps => reps ?? drill.reps ?? 10;

  int get estimatedTotalSeconds {
    final workPerSet = drill.type == 'timed'
        ? effectiveDurationSeconds
        : (effectiveReps * (drill.secondsPerRep ?? 4));
    final restTotal =
        (sets > 1 ? (sets - 1) * restBetweenSetsSeconds : 0) + restAfterSeconds;
    return (workPerSet * sets) + restTotal;
  }

  WorkoutItem copyWith({
    Drill? drill,
    int? sets,
    int? reps,
    int? durationSeconds,
    int? restAfterSeconds,
    int? restBetweenSetsSeconds,
  }) {
    return WorkoutItem(
      drill: drill ?? this.drill,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      restAfterSeconds: restAfterSeconds ?? this.restAfterSeconds,
      restBetweenSetsSeconds:
          restBetweenSetsSeconds ?? this.restBetweenSetsSeconds,
    );
  }
}

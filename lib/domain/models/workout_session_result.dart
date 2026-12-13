import 'package:bankai_basketball/domain/models/drill_result.dart';

/// Aggregated outcome of a completed or partially completed workout session.
///
/// Follows PRD section 14.6 and holds in-memory session results.
class WorkoutSessionResult {
  const WorkoutSessionResult({
    required this.workoutId,
    required this.workoutName,
    required this.category,
    required this.startTime,
    required this.endTime,
    required this.totalActiveSeconds,
    required this.drillResults,
    required this.isPartial,
  });

  final String workoutId;
  final String workoutName;
  final String category;
  final DateTime startTime;
  final DateTime endTime;
  final int totalActiveSeconds;
  final List<DrillResult> drillResults;
  final bool isPartial;

  int get completedDrillsCount =>
      drillResults.where((r) => r.isCompleted).length;

  int get skippedDrillsCount =>
      drillResults.where((r) => !r.isCompleted).length;

  int get totalDrillsCount => drillResults.length;

  String get formattedActiveDuration {
    final minutes = totalActiveSeconds ~/ 60;
    final seconds = totalActiveSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

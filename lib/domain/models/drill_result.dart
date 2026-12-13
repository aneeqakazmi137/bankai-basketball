/// Execution outcome and metrics for an individual drill in a workout.
///
/// Follows PRD section 14.6.
class DrillResult {
  const DrillResult({
    required this.drillId,
    required this.drillName,
    required this.category,
    required this.isCompleted,
    required this.plannedSets,
    required this.actualSets,
    required this.plannedTarget,
    required this.actualTarget,
    required this.activeSeconds,
    this.makes,
    this.attempts,
    this.isModified = false,
  });

  final String drillId;
  final String drillName;
  final String category;
  final bool isCompleted;
  final int plannedSets;
  final int actualSets;
  final int plannedTarget;
  final int actualTarget;
  final int activeSeconds;
  final int? makes;
  final int? attempts;
  final bool isModified;
}

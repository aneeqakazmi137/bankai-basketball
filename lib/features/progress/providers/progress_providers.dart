import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/features/progress/models/progress_models.dart';

/// Selected time range filter on ProgressScreen (Week | Month | All).
class ProgressRangeNotifier extends Notifier<ProgressRange> {
  @override
  ProgressRange build() => ProgressRange.week;

  void setRange(ProgressRange range) => state = range;
}

final progressRangeProvider =
    NotifierProvider<ProgressRangeNotifier, ProgressRange>(
      ProgressRangeNotifier.new,
    );

/// Reactive analytics data provider keyed/reactive to [progressRangeProvider].
///
/// DB/Analytics integration can override this provider or populate via
/// [setAnalyticsData].
class ProgressAnalyticsNotifier extends AsyncNotifier<ProgressAnalyticsData> {
  @override
  Future<ProgressAnalyticsData> build() async {
    final range = ref.watch(progressRangeProvider);
    return ProgressAnalyticsData.empty(range: range);
  }

  void setAnalyticsData(ProgressAnalyticsData data) {
    state = AsyncData(data);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

final progressAnalyticsProvider =
    AsyncNotifierProvider<ProgressAnalyticsNotifier, ProgressAnalyticsData>(
      ProgressAnalyticsNotifier.new,
    );

/// Lookup provider for a single workout session detail by [sessionId].
final sessionDetailProvider = Provider.family<WorkoutHistoryEntry?, String>((
  ref,
  sessionId,
) {
  final analytics = ref.watch(progressAnalyticsProvider).value;
  if (analytics == null) return null;
  for (final entry in analytics.workoutHistory) {
    if (entry.sessionId == sessionId) return entry;
  }
  return null;
});

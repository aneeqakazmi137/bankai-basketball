import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/features/home/models/home_dashboard_data.dart';

/// Notifier managing an active or interrupted workout session snapshot.
///
/// DB integration can override this provider or call [setSnapshot] /
/// [discardSnapshot] / [savePartialSnapshot].
class ActiveSessionSnapshotNotifier
    extends AsyncNotifier<ActiveSessionSnapshot?> {
  @override
  Future<ActiveSessionSnapshot?> build() async => null;

  void setSnapshot(ActiveSessionSnapshot? snapshot) {
    state = AsyncData(snapshot);
  }

  Future<void> discardSnapshot() async {
    state = const AsyncData(null);
  }

  Future<void> savePartialSnapshot() async {
    state = const AsyncData(null);
  }
}

final activeSessionSnapshotProvider =
    AsyncNotifierProvider<
      ActiveSessionSnapshotNotifier,
      ActiveSessionSnapshot?
    >(ActiveSessionSnapshotNotifier.new);

/// Notifier managing reactive Home dashboard metrics, today's recommendation,
/// weekly activity strip, active challenge preview, and recent sessions.
class HomeDashboardNotifier extends AsyncNotifier<HomeDashboardData> {
  @override
  Future<HomeDashboardData> build() async {
    final now = DateTime.now();
    return HomeDashboardData.empty(todayIndex: (now.weekday - 1).clamp(0, 6));
  }

  void setDashboardData(HomeDashboardData data) {
    state = AsyncData(data);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

final homeDashboardProvider =
    AsyncNotifierProvider<HomeDashboardNotifier, HomeDashboardData>(
      HomeDashboardNotifier.new,
    );

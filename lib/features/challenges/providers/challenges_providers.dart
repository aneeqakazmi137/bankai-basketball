import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/features/challenges/models/challenge_models.dart';

/// Notifier providing active (Daily + 2 Weekly), completed, and expired challenges.
///
/// DB/Gamification integration can override or update this provider.
class ChallengesNotifier extends AsyncNotifier<ChallengesState> {
  @override
  Future<ChallengesState> build() async {
    return ChallengesState.defaultInitial();
  }

  void setChallenges(ChallengesState next) {
    state = AsyncData(next);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

final challengesProvider =
    AsyncNotifierProvider<ChallengesNotifier, ChallengesState>(
      ChallengesNotifier.new,
    );

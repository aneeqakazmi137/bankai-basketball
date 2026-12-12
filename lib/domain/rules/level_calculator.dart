import 'dart:math' as math;

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';

/// Pure Dart calculator for player level, rank title, and level progress.
///
/// Follows PRD sections 15.3 and 15.4.
class LevelCalculator {
  const LevelCalculator();

  /// Total cumulative XP required to reach [level].
  int totalXpForLevel(int level) {
    if (level <= 1) return 0;
    return GamificationConstants.levelFormulaMultiplier *
        (level - 1) *
        (level + 2);
  }

  /// Derives the current level from cumulative [totalXp].
  int levelForTotalXp(int totalXp) {
    final safeXp = math.max(0, totalXp);
    var level = 1;
    while (totalXpForLevel(level + 1) <= safeXp) {
      level++;
    }
    return level;
  }

  /// Maps a player [level] to its rank title.
  String rankForLevel(int level) {
    if (level <= GamificationConstants.rankSealedMaxLevel) {
      return GamificationConstants.rankSealed;
    }
    if (level <= GamificationConstants.rankAwakenedMaxLevel) {
      return GamificationConstants.rankAwakened;
    }
    if (level <= GamificationConstants.rankReleasedMaxLevel) {
      return GamificationConstants.rankReleased;
    }
    if (level <= GamificationConstants.rankAscendedMaxLevel) {
      return GamificationConstants.rankAscended;
    }
    return GamificationConstants.rankBankai;
  }

  /// Computes full [LevelInfo] from cumulative [totalXp].
  LevelInfo calculate(int totalXp) {
    final safeXp = math.max(0, totalXp);
    final level = levelForTotalXp(safeXp);
    final currentMin = totalXpForLevel(level);
    final nextMin = totalXpForLevel(level + 1);
    final xpRequired = nextMin - currentMin;
    final xpInto = safeXp - currentMin;
    final fraction = xpRequired > 0
        ? (xpInto / xpRequired).clamp(0.0, 1.0)
        : 0.0;

    return LevelInfo(
      totalXp: safeXp,
      level: level,
      rankTitle: rankForLevel(level),
      currentLevelMinXp: currentMin,
      nextLevelMinXp: nextMin,
      xpIntoCurrentLevel: xpInto,
      xpRequiredForNextLevel: xpRequired,
      progressFraction: fraction,
    );
  }
}

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/rules/level_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = LevelCalculator();

  group('LevelCalculator', () {
    test('totalXpForLevel matches PRD 15.3 table', () {
      expect(calculator.totalXpForLevel(0), 0);
      expect(calculator.totalXpForLevel(1), 0);
      expect(calculator.totalXpForLevel(2), 100);
      expect(calculator.totalXpForLevel(3), 250);
      expect(calculator.totalXpForLevel(5), 700);
      expect(calculator.totalXpForLevel(10), 2700);
      expect(calculator.totalXpForLevel(20), 10450);
      expect(calculator.totalXpForLevel(30), 23200);
    });

    test(
      'levelForTotalXp handles exact thresholds and just-below boundaries',
      () {
        expect(calculator.levelForTotalXp(-10), 1);
        expect(calculator.levelForTotalXp(0), 1);
        expect(calculator.levelForTotalXp(99), 1);
        expect(calculator.levelForTotalXp(100), 2);
        expect(calculator.levelForTotalXp(249), 2);
        expect(calculator.levelForTotalXp(250), 3);
        expect(calculator.levelForTotalXp(699), 4);
        expect(calculator.levelForTotalXp(700), 5);
        expect(calculator.levelForTotalXp(2699), 9);
        expect(calculator.levelForTotalXp(2700), 10);
        expect(calculator.levelForTotalXp(10449), 19);
        expect(calculator.levelForTotalXp(10450), 20);
        expect(calculator.levelForTotalXp(23199), 29);
        expect(calculator.levelForTotalXp(23200), 30);
      },
    );

    test('rankForLevel maps every rank threshold correctly', () {
      expect(calculator.rankForLevel(1), GamificationConstants.rankSealed);
      expect(calculator.rankForLevel(4), GamificationConstants.rankSealed);
      expect(calculator.rankForLevel(5), GamificationConstants.rankAwakened);
      expect(calculator.rankForLevel(9), GamificationConstants.rankAwakened);
      expect(calculator.rankForLevel(10), GamificationConstants.rankReleased);
      expect(calculator.rankForLevel(19), GamificationConstants.rankReleased);
      expect(calculator.rankForLevel(20), GamificationConstants.rankAscended);
      expect(calculator.rankForLevel(29), GamificationConstants.rankAscended);
      expect(calculator.rankForLevel(30), GamificationConstants.rankBankai);
      expect(calculator.rankForLevel(45), GamificationConstants.rankBankai);
    });

    test('calculate computes progress fraction accurately', () {
      final level1Start = calculator.calculate(0);
      expect(level1Start.level, 1);
      expect(level1Start.rankTitle, GamificationConstants.rankSealed);
      expect(level1Start.currentLevelMinXp, 0);
      expect(level1Start.nextLevelMinXp, 100);
      expect(level1Start.progressFraction, 0.0);

      final level1Mid = calculator.calculate(50);
      expect(level1Mid.level, 1);
      expect(level1Mid.xpIntoCurrentLevel, 50);
      expect(level1Mid.xpRequiredForNextLevel, 100);
      expect(level1Mid.progressFraction, 0.5);

      final level2Mid = calculator.calculate(175);
      expect(level2Mid.level, 2);
      expect(level2Mid.currentLevelMinXp, 100);
      expect(level2Mid.nextLevelMinXp, 250);
      expect(level2Mid.xpIntoCurrentLevel, 75);
      expect(level2Mid.xpRequiredForNextLevel, 150);
      expect(level2Mid.progressFraction, 0.5);

      final level30 = calculator.calculate(23200);
      expect(level30.level, 30);
      expect(level30.rankTitle, GamificationConstants.rankBankai);
      expect(level30.progressFraction, 0.0);
    });
  });
}

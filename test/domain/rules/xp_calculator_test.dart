import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/rules/xp_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = XpCalculator();

  group('XpCalculator', () {
    test('matches PRD 15.2 example calculation (96 XP)', () {
      final result = calculator.calculate(
        completedDrillsCount: 6,
        isPartial: false,
        activeSeconds: 20 * 60,
        currentStreak: 3,
        isFirstQualifyingSessionToday: true,
        workoutXpEarnedToday: 0,
      );

      expect(result.drillXp, 60);
      expect(result.completionBonus, 20);
      expect(result.timeBonus, 10);
      expect(result.streakBonus, 6);
      expect(result.rawTotal, 96);
      expect(result.awardedTotal, 96);
      expect(result.wasCapped, isFalse);
      expect(result.remainingDailyCapAfter, 250 - 96);
    });

    test(
      'partial workout omits completion bonus but keeps drill and time XP',
      () {
        final result = calculator.calculate(
          completedDrillsCount: 4,
          isPartial: true,
          activeSeconds: 600,
          currentStreak: 2,
          isFirstQualifyingSessionToday: true,
          workoutXpEarnedToday: 0,
        );

        expect(result.drillXp, 40);
        expect(result.completionBonus, 0);
        expect(result.timeBonus, 5);
        expect(result.streakBonus, 4);
        expect(result.awardedTotal, 49);
      },
    );

    test('zero completed drills awards no completion or streak bonus', () {
      final result = calculator.calculate(
        completedDrillsCount: 0,
        isPartial: false,
        activeSeconds: 300,
        currentStreak: 5,
        isFirstQualifyingSessionToday: true,
        workoutXpEarnedToday: 0,
      );

      expect(result.drillXp, 0);
      expect(result.completionBonus, 0);
      expect(result.timeBonus, 2);
      expect(result.streakBonus, 0);
      expect(result.awardedTotal, 2);
    });

    test('caps time bonus at 15 XP (30+ active minutes)', () {
      final underCap = calculator.calculate(
        completedDrillsCount: 1,
        isPartial: true,
        activeSeconds: 239,
        currentStreak: 0,
        isFirstQualifyingSessionToday: false,
        workoutXpEarnedToday: 0,
      );
      expect(underCap.timeBonus, 1);

      final atCap = calculator.calculate(
        completedDrillsCount: 1,
        isPartial: true,
        activeSeconds: 60 * 60,
        currentStreak: 0,
        isFirstQualifyingSessionToday: false,
        workoutXpEarnedToday: 0,
      );
      expect(atCap.timeBonus, GamificationConstants.maxTimeBonusXp);
    });

    test('caps streak bonus at 14 XP and applies once per day', () {
      final cappedStreak = calculator.calculate(
        completedDrillsCount: 1,
        isPartial: false,
        activeSeconds: 120,
        currentStreak: 15,
        isFirstQualifyingSessionToday: true,
        workoutXpEarnedToday: 0,
      );
      expect(cappedStreak.streakBonus, 14);

      final secondSession = calculator.calculate(
        completedDrillsCount: 1,
        isPartial: false,
        activeSeconds: 120,
        currentStreak: 15,
        isFirstQualifyingSessionToday: false,
        workoutXpEarnedToday: 0,
      );
      expect(secondSession.streakBonus, 0);
    });

    test('enforces 250 daily workout XP cap', () {
      final partialCap = calculator.calculate(
        completedDrillsCount: 6,
        isPartial: false,
        activeSeconds: 1200,
        currentStreak: 3,
        isFirstQualifyingSessionToday: true,
        workoutXpEarnedToday: 200,
      );

      expect(partialCap.rawTotal, 96);
      expect(partialCap.awardedTotal, 50);
      expect(partialCap.wasCapped, isTrue);
      expect(partialCap.remainingDailyCapAfter, 0);

      final alreadyCapped = calculator.calculate(
        completedDrillsCount: 6,
        isPartial: false,
        activeSeconds: 1200,
        currentStreak: 0,
        isFirstQualifyingSessionToday: false,
        workoutXpEarnedToday: 250,
      );

      expect(alreadyCapped.rawTotal, 90);
      expect(alreadyCapped.awardedTotal, 0);
      expect(alreadyCapped.wasCapped, isTrue);
      expect(alreadyCapped.remainingDailyCapAfter, 0);
    });

    test('clamps negative inputs safely to zero', () {
      final result = calculator.calculate(
        completedDrillsCount: -3,
        isPartial: false,
        activeSeconds: -120,
        currentStreak: -5,
        isFirstQualifyingSessionToday: true,
        workoutXpEarnedToday: -50,
      );

      expect(result.rawTotal, 0);
      expect(result.awardedTotal, 0);
      expect(result.remainingDailyCapAfter, 250);
    });
  });
}

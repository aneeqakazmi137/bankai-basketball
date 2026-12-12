import 'package:bankai_basketball/domain/rules/streak_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = StreakCalculator();

  group('StreakCalculator', () {
    test('returns zeros for empty history', () {
      final result = calculator.calculate(
        activeLocalDates: [],
        todayLocalDate: '2026-11-22',
      );

      expect(result.currentStreak, 0);
      expect(result.bestStreak, 0);
      expect(result.isActiveToday, isFalse);
      expect(result.distinctActiveDates, isEmpty);
    });

    test('handles only today active', () {
      final result = calculator.calculate(
        activeLocalDates: ['2026-11-22'],
        todayLocalDate: '2026-11-22',
      );

      expect(result.currentStreak, 1);
      expect(result.bestStreak, 1);
      expect(result.isActiveToday, isTrue);
    });

    test('handles yesterday only and tolerance boundary (R=1)', () {
      final yesterday = calculator.calculate(
        activeLocalDates: ['2026-11-21'],
        todayLocalDate: '2026-11-22',
      );
      expect(yesterday.currentStreak, 1);
      expect(yesterday.bestStreak, 1);
      expect(yesterday.isActiveToday, isFalse);

      // One missed day (2026-11-21 missed, active on 2026-11-20) -> alive!
      final oneGapDay = calculator.calculate(
        activeLocalDates: ['2026-11-20'],
        todayLocalDate: '2026-11-22',
      );
      expect(oneGapDay.currentStreak, 1);
      expect(oneGapDay.bestStreak, 1);

      // Two missed days (2026-11-20 and 2026-11-21 missed) -> broken!
      final twoGapDays = calculator.calculate(
        activeLocalDates: ['2026-11-19'],
        todayLocalDate: '2026-11-22',
      );
      expect(twoGapDays.currentStreak, 0);
      expect(twoGapDays.bestStreak, 1);
    });

    test('matches PRD 15.5 examples (Mon/Tue/Thu/Fri and Mon/Thu)', () {
      // 2026-11-16 is Mon, 17 Tue, 19 Thu, 20 Fri
      final streak4 = calculator.calculate(
        activeLocalDates: [
          '2026-11-16',
          '2026-11-17',
          '2026-11-19',
          '2026-11-20',
        ],
        todayLocalDate: '2026-11-20',
      );
      expect(streak4.currentStreak, 4);
      expect(streak4.bestStreak, 4);

      final broken = calculator.calculate(
        activeLocalDates: ['2026-11-16', '2026-11-19'],
        todayLocalDate: '2026-11-19',
      );
      expect(broken.currentStreak, 1);
      expect(broken.bestStreak, 1);
    });

    test('tracks historical best streak longer than current streak', () {
      final result = calculator.calculate(
        activeLocalDates: [
          // Older 5-day chain
          '2026-11-01',
          '2026-11-02',
          '2026-11-04',
          '2026-11-05',
          '2026-11-07',
          // Gap of 4 days
          // Newer 2-day chain
          '2026-11-11',
          '2026-11-12',
        ],
        todayLocalDate: '2026-11-12',
      );

      expect(result.currentStreak, 2);
      expect(result.bestStreak, 5);
    });

    test(
      'deduplicates repeated dates and ignores unsorted/future/invalid dates',
      () {
        final result = calculator.calculate(
          activeLocalDates: [
            '2026-11-22',
            '2026-11-20',
            '2026-11-22',
            '2026-11-21',
            '2026-11-25', // future date
            'invalid-date',
            '2026-02-30', // impossible calendar date
          ],
          todayLocalDate: '2026-11-22',
        );

        expect(result.currentStreak, 3);
        expect(result.bestStreak, 3);
        expect(result.distinctActiveDates, [
          '2026-11-22',
          '2026-11-21',
          '2026-11-20',
        ]);
      },
    );

    test('returns zeros when todayLocalDate is invalid', () {
      final result = calculator.calculate(
        activeLocalDates: ['2026-11-22'],
        todayLocalDate: 'not-a-date',
      );
      expect(result.currentStreak, 0);
      expect(result.bestStreak, 0);
    });
  });
}

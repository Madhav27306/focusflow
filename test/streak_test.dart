import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/focus/domain/streak.dart';

void main() {
  test('streak increments, holds, or resets from the last session day', () {
    final continued = applyCompletedSession(
      currentStreak: 3,
      longestStreak: 4,
      totalFocusMinutes: 100,
      lastSessionDay: '2026-12-06',
      today: '2026-12-07',
      yesterday: '2026-12-06',
      minutes: 25,
    );
    expect(continued.currentStreak, 4);
    expect(continued.longestStreak, 4);
    expect(continued.totalFocusMinutes, 125);

    final sameDay = applyCompletedSession(
      currentStreak: 4,
      longestStreak: 4,
      totalFocusMinutes: 125,
      lastSessionDay: '2026-12-07',
      today: '2026-12-07',
      yesterday: '2026-12-06',
      minutes: 15,
    );
    expect(sameDay.currentStreak, 4);
    expect(sameDay.totalFocusMinutes, 140);

    final reset = applyCompletedSession(
      currentStreak: 4,
      longestStreak: 9,
      totalFocusMinutes: 140,
      lastSessionDay: '2026-12-01',
      today: '2026-12-07',
      yesterday: '2026-12-06',
      minutes: 50,
    );
    expect(reset.currentStreak, 1);
    expect(reset.longestStreak, 9);
    expect(reset.totalFocusMinutes, 190);

    final first = applyCompletedSession(
      currentStreak: 0,
      longestStreak: 0,
      totalFocusMinutes: 0,
      lastSessionDay: null,
      today: '2026-12-07',
      yesterday: '2026-12-06',
      minutes: 25,
    );
    expect(first.currentStreak, 1);
    expect(first.longestStreak, 1);
  });
}

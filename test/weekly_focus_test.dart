import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/focus/domain/focus_session.dart';
import 'package:focusflow/features/stats/domain/weekly_focus.dart';

void main() {
  test('weekly chart sums this week and totals include every session', () {
    final sessions = [
      _session('mon', DateTime(2026, 12, 7, 9), 25),
      _session('mon-later', DateTime(2026, 12, 7, 18), 15),
      _session('wed', DateTime(2026, 12, 9, 8), 50),
      _session('last-week', DateTime(2026, 11, 30, 8), 25),
    ];

    final week = summarizeSessions(sessions, DateTime(2026, 12, 10, 12));

    expect(week.weekStart, DateTime(2026, 12, 7));
    expect(week.minutesByWeekday, [40, 0, 50, 0, 0, 0, 0]);
    expect(week.totalSessions, 4);
    expect(week.totalFocusMinutes, 115);
  });
}

FocusSession _session(String id, DateTime startedAt, int minutes) {
  return FocusSession(
    id: id,
    taskId: 'task',
    taskTitle: 'Deep work',
    startedAt: startedAt,
    minutes: minutes,
  );
}

import '../../focus/domain/focus_session.dart';

/// Focused minutes for the calendar week that contains [weekStart] (Monday).
class WeeklyFocus {
  const WeeklyFocus({
    required this.weekStart,
    required this.minutesByWeekday,
    required this.totalSessions,
    required this.totalFocusMinutes,
  });

  /// Monday of the summarized week, in local time.
  final DateTime weekStart;

  /// Index 0 is Monday through index 6, Sunday.
  final List<int> minutesByWeekday;
  final int totalSessions;
  final int totalFocusMinutes;

  int get peakMinutes {
    var peak = 0;
    for (final minutes in minutesByWeekday) {
      if (minutes > peak) {
        peak = minutes;
      }
    }
    return peak;
  }
}

/// Sums [sessions] into the Monday–Sunday week that contains [now].
///
/// Day buckets use the local calendar date, so a daylight-saving shift does
/// not move a session into the neighboring day.
WeeklyFocus summarizeSessions(Iterable<FocusSession> sessions, DateTime now) {
  final localNow = now.toLocal();
  final weekStart = DateTime(
    localNow.year,
    localNow.month,
    localNow.day,
  ).subtract(Duration(days: localNow.weekday - DateTime.monday));
  final minutesByWeekday = List<int>.filled(7, 0);
  var totalSessions = 0;
  var totalFocusMinutes = 0;

  for (final session in sessions) {
    totalSessions += 1;
    totalFocusMinutes += session.minutes;
    final started = session.startedAt.toLocal();
    for (var index = 0; index < 7; index++) {
      final bucket = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day + index,
      );
      if (bucket.year == started.year &&
          bucket.month == started.month &&
          bucket.day == started.day) {
        minutesByWeekday[index] += session.minutes;
        break;
      }
    }
  }

  return WeeklyFocus(
    weekStart: weekStart,
    minutesByWeekday: minutesByWeekday,
    totalSessions: totalSessions,
    totalFocusMinutes: totalFocusMinutes,
  );
}

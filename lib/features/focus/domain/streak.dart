class Streak {
  const Streak({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalFocusMinutes,
  });

  static const empty = Streak(
    currentStreak: 0,
    longestStreak: 0,
    totalFocusMinutes: 0,
  );

  final int currentStreak;
  final int longestStreak;
  final int totalFocusMinutes;
}

class StreakUpdate {
  const StreakUpdate({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalFocusMinutes,
    required this.lastSessionDay,
  });

  final int currentStreak;
  final int longestStreak;
  final int totalFocusMinutes;
  final String lastSessionDay;
}

/// Calendar day as `yyyy-MM-dd` in the device's local timezone.
String calendarDay(DateTime date) {
  final local = date.toLocal();
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String previousCalendarDay(DateTime date) {
  final local = date.toLocal();
  final today = DateTime(local.year, local.month, local.day);
  return calendarDay(today.subtract(const Duration(days: 1)));
}

/// Applies one completed session to the streak stored on `users/{uid}`.
StreakUpdate applyCompletedSession({
  required int currentStreak,
  required int longestStreak,
  required int totalFocusMinutes,
  required String? lastSessionDay,
  required String today,
  required String yesterday,
  required int minutes,
}) {
  final int nextCurrent;
  if (lastSessionDay == today) {
    nextCurrent = currentStreak;
  } else if (lastSessionDay == yesterday) {
    nextCurrent = currentStreak + 1;
  } else {
    nextCurrent = 1;
  }
  return StreakUpdate(
    currentStreak: nextCurrent,
    longestStreak: nextCurrent > longestStreak ? nextCurrent : longestStreak,
    totalFocusMinutes: totalFocusMinutes + minutes,
    lastSessionDay: today,
  );
}

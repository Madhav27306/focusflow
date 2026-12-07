/// Minutes focused for each weekday, Monday through Sunday.
class WeeklyFocus {
  const WeeklyFocus({required this.minutesByWeekday});

  final List<int> minutesByWeekday;

  static const empty = WeeklyFocus(minutesByWeekday: [0, 0, 0, 0, 0, 0, 0]);
}

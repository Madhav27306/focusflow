class AppSettings {
  const AppSettings({required this.dailyFocusGoalMinutes});

  final int dailyFocusGoalMinutes;

  static const defaults = AppSettings(dailyFocusGoalMinutes: 25);
}

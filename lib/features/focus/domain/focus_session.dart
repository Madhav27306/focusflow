class FocusSession {
  const FocusSession({
    required this.id,
    required this.taskId,
    required this.taskTitle,
    required this.startedAt,
    required this.minutes,
  });

  final String id;
  final String taskId;
  final String taskTitle;
  final DateTime startedAt;
  final int minutes;
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.done,
    required this.focusMinutes,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final bool done;
  final int focusMinutes;
}

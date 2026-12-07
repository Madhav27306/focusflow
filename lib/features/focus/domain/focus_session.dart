class FocusSession {
  const FocusSession({
    required this.id,
    required this.minutes,
    required this.completed,
  });

  final String id;
  final int minutes;
  final bool completed;
}

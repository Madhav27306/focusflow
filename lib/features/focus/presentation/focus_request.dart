import 'package:flutter_riverpod/flutter_riverpod.dart';

class FocusRequest {
  FocusRequest({
    required this.taskId,
    required this.taskTitle,
    required this.minutes,
  }) : id = DateTime.now().microsecondsSinceEpoch.toString();

  final String id;
  final String taskId;
  final String taskTitle;
  final int minutes;
}

class FocusRequestController extends Notifier<FocusRequest?> {
  @override
  FocusRequest? build() => null;

  void open(FocusRequest request) => state = request;

  void clear() => state = null;
}

final focusRequestProvider =
    NotifierProvider<FocusRequestController, FocusRequest?>(
      FocusRequestController.new,
    );

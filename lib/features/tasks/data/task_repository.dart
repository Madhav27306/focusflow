import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/task.dart';

final taskRepositoryProvider = Provider<TaskStore?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) {
    return null;
  }
  return TaskRepository(firestore: FirebaseFirestore.instance, uid: uid);
});

final tasksProvider = StreamProvider<List<Task>>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  if (repository == null) {
    return const Stream.empty();
  }
  return repository.watchTasks();
});

abstract interface class TaskStore {
  Stream<List<Task>> watchTasks();

  Future<void> addTask({required String title, required int focusMinutes});

  Future<void> setDone(String id, {required bool done});

  Future<void> deleteTask(String id);
}

class TaskRepository implements TaskStore {
  TaskRepository({required FirebaseFirestore firestore, required String uid})
    : _tasks = firestore.collection('users').doc(uid).collection('tasks');

  final CollectionReference<Map<String, dynamic>> _tasks;

  @override
  Stream<List<Task>> watchTasks() {
    return _tasks
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return Task(
              id: doc.id,
              title: data['title'] as String? ?? '',
              createdAt: _createdAt(data['createdAt']),
              done: data['done'] as bool? ?? false,
              focusMinutes: data['focusMinutes'] as int? ?? 25,
            );
          }).toList(),
        );
  }

  @override
  Future<void> addTask({
    required String title,
    required int focusMinutes,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Task title is required');
    }
    return _tasks.add({
      'title': trimmed,
      'createdAt': Timestamp.fromDate(DateTime.now().toUtc()),
      'done': false,
      'focusMinutes': focusMinutes < 1 ? 1 : focusMinutes,
    });
  }

  @override
  Future<void> setDone(String id, {required bool done}) {
    return _tasks.doc(id).update({'done': done});
  }

  @override
  Future<void> deleteTask(String id) {
    return _tasks.doc(id).delete();
  }
}

DateTime _createdAt(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

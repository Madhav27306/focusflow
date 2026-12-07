import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/task.dart';

final taskRepositoryProvider = Provider<TaskRepository?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) {
    return null;
  }
  return TaskRepository(firestore: FirebaseFirestore.instance, uid: uid);
});

class TaskRepository {
  TaskRepository({required FirebaseFirestore firestore, required String uid})
    : _tasks = firestore.collection('users').doc(uid).collection('tasks');

  final CollectionReference<Map<String, dynamic>> _tasks;

  Stream<List<Task>> watchTasks() {
    return _tasks.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Task(
          id: doc.id,
          title: data['title'] as String? ?? '',
          done: data['done'] as bool? ?? false,
        );
      }).toList();
    });
  }
}

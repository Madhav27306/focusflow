import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/focus_session.dart';

/// Reads focus sessions stored at `users/{uid}/sessions`.
class FocusSessionRepository {
  FocusSessionRepository({
    required FirebaseFirestore firestore,
    required String uid,
  }) : _sessions = firestore
           .collection('users')
           .doc(uid)
           .collection('sessions');

  final CollectionReference<Map<String, dynamic>> _sessions;

  Stream<List<FocusSession>> watchSessions() {
    return _sessions.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return FocusSession(
          id: doc.id,
          minutes: data['minutes'] as int? ?? 0,
          completed: data['completed'] as bool? ?? false,
        );
      }).toList();
    });
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/focus_session.dart';
import '../domain/streak.dart';

final focusSessionRepositoryProvider = Provider<FocusSessionRepository?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) {
    return null;
  }
  return FocusSessionRepository(
    firestore: FirebaseFirestore.instance,
    uid: uid,
  );
});

final streakProvider = StreamProvider<Streak>((ref) {
  final repository = ref.watch(focusSessionRepositoryProvider);
  if (repository == null) {
    return Stream.value(Streak.empty);
  }
  return repository.watchStreak();
});

final sessionsProvider = StreamProvider<List<FocusSession>>((ref) {
  final repository = ref.watch(focusSessionRepositoryProvider);
  if (repository == null) {
    return Stream.value(const []);
  }
  return repository.watchSessions();
});

class FocusSessionRepository {
  FocusSessionRepository({
    required FirebaseFirestore firestore,
    required String uid,
  }) : _firestore = firestore,
       _user = firestore.collection('users').doc(uid),
       _sessions = firestore
           .collection('users')
           .doc(uid)
           .collection('sessions');

  final FirebaseFirestore _firestore;
  final DocumentReference<Map<String, dynamic>> _user;
  final CollectionReference<Map<String, dynamic>> _sessions;

  Stream<Streak> watchStreak() {
    return _user.snapshots().map((snapshot) {
      final data = snapshot.data();
      return Streak(
        currentStreak: _asInt(data?['currentStreak']),
        longestStreak: _asInt(data?['longestStreak']),
        totalFocusMinutes: _asInt(data?['totalFocusMinutes']),
      );
    });
  }

  Stream<List<FocusSession>> watchSessions() {
    return _sessions.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final startedAt = data['startedAt'];
        return FocusSession(
          id: doc.id,
          taskId: data['taskId'] as String? ?? '',
          taskTitle: data['taskTitle'] as String? ?? '',
          startedAt: startedAt is Timestamp
              ? startedAt.toDate()
              : DateTime.fromMillisecondsSinceEpoch(0),
          minutes: _asInt(data['minutes']),
        );
      }).toList();
    });
  }

  /// Writes the session and the streak together. A repeat call with the same
  /// [sessionId] does not count the session twice.
  Future<void> recordCompletion({
    required String sessionId,
    required String taskId,
    required String taskTitle,
    required DateTime startedAt,
    required int minutes,
    DateTime? completedAt,
  }) {
    final finishedAt = completedAt ?? DateTime.now();
    return _firestore.runTransaction((transaction) async {
      final sessionRef = _sessions.doc(sessionId);
      final existingSession = await transaction.get(sessionRef);
      final userSnapshot = await transaction.get(_user);
      if (existingSession.exists) {
        return;
      }

      final data = userSnapshot.data();
      final update = applyCompletedSession(
        currentStreak: _asInt(data?['currentStreak']),
        longestStreak: _asInt(data?['longestStreak']),
        totalFocusMinutes: _asInt(data?['totalFocusMinutes']),
        lastSessionDay: data?['lastSessionDay'] as String?,
        today: calendarDay(finishedAt),
        yesterday: previousCalendarDay(finishedAt),
        minutes: minutes,
      );

      transaction
        ..set(sessionRef, {
          'taskId': taskId,
          'taskTitle': taskTitle,
          'startedAt': Timestamp.fromDate(startedAt.toUtc()),
          'minutes': minutes,
        })
        ..set(_user, {
          'currentStreak': update.currentStreak,
          'longestStreak': update.longestStreak,
          'totalFocusMinutes': update.totalFocusMinutes,
          'lastSessionDay': update.lastSessionDay,
        }, SetOptions(merge: true));
    });
  }
}

int _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return 0;
}

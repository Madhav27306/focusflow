import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/weekly_focus.dart';

final statsRepositoryProvider = Provider<StatsRepository?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) {
    return null;
  }
  return StatsRepository(firestore: FirebaseFirestore.instance, uid: uid);
});

class StatsRepository {
  StatsRepository({required FirebaseFirestore firestore, required String uid})
    : _week = firestore
          .collection('users')
          .doc(uid)
          .collection('stats')
          .doc('week');

  final DocumentReference<Map<String, dynamic>> _week;

  Stream<WeeklyFocus> watchWeek() {
    return _week.snapshots().map((snapshot) {
      final raw = snapshot.data()?['minutesByWeekday'];
      if (raw is! List || raw.length != 7) {
        return WeeklyFocus.empty;
      }
      return WeeklyFocus(
        minutesByWeekday: [
          for (final value in raw) value is int ? value : 0,
        ],
      );
    });
  }
}

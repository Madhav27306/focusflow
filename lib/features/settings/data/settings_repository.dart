import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) {
    return null;
  }
  return SettingsRepository(firestore: FirebaseFirestore.instance, uid: uid);
});

class SettingsRepository {
  SettingsRepository({
    required FirebaseFirestore firestore,
    required String uid,
  }) : _preferences = firestore
           .collection('users')
           .doc(uid)
           .collection('settings')
           .doc('preferences');

  final DocumentReference<Map<String, dynamic>> _preferences;

  Stream<AppSettings> watch() {
    return _preferences.snapshots().map((snapshot) {
      final minutes = snapshot.data()?['dailyFocusGoalMinutes'];
      if (minutes is! int) {
        return AppSettings.defaults;
      }
      return AppSettings(dailyFocusGoalMinutes: minutes);
    });
  }
}

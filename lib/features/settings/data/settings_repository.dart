import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/data/auth_repository.dart';
import '../../focus/domain/timer_engine.dart';

final settingsRepositoryProvider = Provider<SettingsRepository?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) {
    return null;
  }
  return SettingsRepository(firestore: FirebaseFirestore.instance, uid: uid);
});

/// Display name stored on `users/{uid}`, separate from the Auth profile.
final displayNameProvider = StreamProvider<String?>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  if (repository == null) {
    return Stream.value(null);
  }
  return repository.watchDisplayName();
});

/// Default length for a new task. Stored on this device, not in Firestore.
final defaultFocusMinutesProvider =
    NotifierProvider<DefaultFocusMinutesController, int>(
      DefaultFocusMinutesController.new,
    );

class DefaultFocusMinutesController extends Notifier<int> {
  static const storageKey = 'default_focus_minutes';

  var _loaded = false;
  var _generation = 0;

  @override
  int build() => 25;

  Future<void> hydrate() async {
    if (_loaded) {
      return;
    }
    _loaded = true;
    final generation = _generation;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (generation != _generation) {
        return;
      }
      final stored = prefs.getInt(storageKey);
      if (stored != null && TimerEngine.choices.contains(stored)) {
        state = stored;
      }
    } on Object {
      _loaded = false;
    }
  }

  Future<void> setMinutes(int minutes) async {
    if (!TimerEngine.choices.contains(minutes)) {
      return;
    }
    _generation += 1;
    state = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(storageKey, minutes);
  }
}

class SettingsRepository {
  SettingsRepository({
    required FirebaseFirestore firestore,
    required String uid,
  }) : _firestore = firestore,
       _user = firestore.collection('users').doc(uid);

  static const _collections = ['tasks', 'sessions', 'stats', 'settings'];

  final FirebaseFirestore _firestore;
  final DocumentReference<Map<String, dynamic>> _user;

  Stream<String?> watchDisplayName() {
    return _user.snapshots().map((snapshot) {
      final name = snapshot.data()?['displayName'];
      if (name is! String) {
        return null;
      }
      final trimmed = name.trim();
      return trimmed.isEmpty ? null : trimmed;
    });
  }

  Future<void> setDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Display name is required');
    }
    return _user.set({'displayName': trimmed}, SetOptions(merge: true));
  }

  /// Removes the user document and the known subcollections under it.
  ///
  /// Firestore does not delete subcollections with the parent document.
  Future<void> deleteUserData() async {
    for (final name in _collections) {
      await _deleteCollection(_user.collection(name));
    }
    await _user.delete();
  }

  Future<void> _deleteCollection(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    while (true) {
      final snapshot = await collection.limit(450).get();
      if (snapshot.docs.isEmpty) {
        return;
      }
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}

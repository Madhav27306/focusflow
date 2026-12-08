import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/auth_user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

/// Signed-in user, driven by [FirebaseAuth.authStateChanges].
final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  String? _pendingDisplayName;

  Stream<AuthUser?> authStateChanges() {
    return _auth.authStateChanges().map((user) {
      if (user == null) {
        _pendingDisplayName = null;
        return null;
      }
      final profileName = user.displayName?.trim();
      return AuthUser(
        uid: user.uid,
        email: user.email,
        isAnonymous: user.isAnonymous,
        displayName: (profileName == null || profileName.isEmpty)
            ? _pendingDisplayName
            : profileName,
      );
    });
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) {
    _pendingDisplayName = null;
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final trimmedName = name.trim();
    _pendingDisplayName = trimmedName.isEmpty ? null : trimmedName;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (_pendingDisplayName != null) {
        await credential.user?.updateDisplayName(_pendingDisplayName);
      }
    } catch (error) {
      _pendingDisplayName = null;
      rethrow;
    }
  }

  Future<void> signInAnonymously() async {
    _pendingDisplayName = 'Guest';
    try {
      final credential = await _auth.signInAnonymously();
      await credential.user?.updateDisplayName('Guest');
    } catch (error) {
      _pendingDisplayName = null;
      rethrow;
    }
  }

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _pendingDisplayName = trimmed;
    await _auth.currentUser?.updateDisplayName(trimmed);
  }

  Future<void> signOut() {
    _pendingDisplayName = null;
    return _auth.signOut();
  }
}

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Email or password is incorrect.',
      'email-already-in-use' => 'An account already exists for that email.',
      'weak-password' => 'Use at least 6 characters.',
      'operation-not-allowed' => 'That sign-in method is not enabled yet.',
      'too-many-requests' => 'Too many attempts. Try again in a little while.',
      _ => error.message ?? 'Something went wrong. Try again.',
    };
  }
  return 'Something went wrong. Try again.';
}

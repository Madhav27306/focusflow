/// Signed-in FocusFlow user, independent of the Firebase SDK type.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.isAnonymous,
    this.email,
    this.displayName,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final bool isAnonymous;

  /// Name shown on Today: profile name, then email, then Guest.
  String get displayLabel {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) {
      return name;
    }
    if (isAnonymous) {
      return 'Guest';
    }
    final mail = email;
    if (mail != null && mail.contains('@')) {
      final local = mail.split('@').first.trim();
      if (local.isNotEmpty) {
        return local;
      }
    }
    return 'there';
  }
}

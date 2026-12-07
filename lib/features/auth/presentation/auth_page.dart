import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../domain/auth_user.dart';

class AuthPage extends ConsumerWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: auth.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Auth unavailable: $error')),
        data: (user) => _AccountBody(user: user),
      ),
    );
  }
}

class _AccountBody extends ConsumerWidget {
  const _AccountBody({required this.user});

  final AuthUser? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = user != null;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          signedIn ? (user!.email ?? user!.uid) : 'Not signed in',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          signedIn
              ? 'Your tasks, sessions, and streaks sync under users/${user!.uid}.'
              : 'Sign-in lands in a later phase. Until then, data stays on this device only when a session exists.',
        ),
        if (signedIn) ...[
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: const Text('Sign out'),
          ),
        ],
      ],
    );
  }
}

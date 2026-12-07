import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_repository.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final repository = ref.watch(settingsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(user?.displayLabel ?? 'Account'),
            subtitle: Text(
              user == null
                  ? 'Not signed in'
                  : user.isAnonymous
                  ? 'Guest session'
                  : (user.email ?? 'Signed in'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              final confirmed = await showAdaptiveDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog.adaptive(
                    title: const Text('Sign out?'),
                    content: const Text(
                      'You can sign back in with email or as a guest.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Sign out'),
                      ),
                    ],
                  );
                },
              );
              if (confirmed != true || !context.mounted) {
                return;
              }
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
          if (repository == null)
            const ListTile(
              leading: Icon(Icons.flag_outlined),
              title: Text('Daily focus goal'),
              subtitle: Text('25 minutes'),
            )
          else
            StreamBuilder<AppSettings>(
              stream: repository.watch(),
              builder: (context, snapshot) {
                final minutes =
                    snapshot.data?.dailyFocusGoalMinutes ??
                    AppSettings.defaults.dailyFocusGoalMinutes;
                return ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Daily focus goal'),
                  subtitle: Text('$minutes minutes'),
                );
              },
            ),
        ],
      ),
    );
  }
}

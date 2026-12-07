import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
            title: const Text('Account'),
            subtitle: Text(user?.email ?? 'Not signed in'),
            onTap: () => context.push('/auth'),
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

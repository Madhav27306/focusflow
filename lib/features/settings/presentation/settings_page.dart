import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_repository.dart';
import '../data/settings_repository.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _nameController = TextEditingController();
  var _nameEdited = false;
  var _applyingName = false;
  var _savingName = false;
  var _deleting = false;

  @override
  void initState() {
    super.initState();
    final authName = ref.read(authStateProvider).value?.displayName?.trim();
    if (authName != null && authName.isNotEmpty) {
      _nameController.text = authName;
    }
    unawaited(ref.read(defaultFocusMinutesProvider.notifier).hydrate());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _applyRemoteName(String? name) {
    if (_nameEdited || name == null || name.isEmpty) {
      return;
    }
    if (_nameController.text == name) {
      return;
    }
    _applyingName = true;
    _nameController.text = name;
    _applyingName = false;
  }

  Future<void> _saveName() async {
    final repository = ref.read(settingsRepositoryProvider);
    final name = _nameController.text.trim();
    if (repository == null || name.isEmpty || _savingName) {
      return;
    }
    setState(() => _savingName = true);
    try {
      await repository.setDisplayName(name);
      try {
        await ref.read(authRepositoryProvider).updateDisplayName(name);
      } on Object {
        // The name shown in the app is the Firestore field.
      }
      _nameEdited = false;
      _showMessage('Display name saved.');
    } on Object {
      _showMessage('Could not save your display name.');
    } finally {
      if (mounted) {
        setState(() => _savingName = false);
      }
    }
  }

  Future<void> _signOut() async {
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
    if (confirmed != true || !mounted) {
      return;
    }
    await ref.read(authRepositoryProvider).signOut();
  }

  Future<void> _deleteData() async {
    final repository = ref.read(settingsRepositoryProvider);
    if (repository == null || _deleting) {
      return;
    }
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog.adaptive(
          title: const Text('Delete your data?'),
          content: const Text(
            'This removes your tasks, focus sessions, streak, and display '
            'name from FocusFlow. Your sign-in account stays.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _deleting = true);
    try {
      await repository.deleteUserData();
      _showMessage('Your FocusFlow data was deleted.');
    } on Object {
      _showMessage('Could not delete your data.');
    } finally {
      if (mounted) {
        setState(() => _deleting = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(authStateProvider).value;
    final minutes = ref.watch(defaultFocusMinutesProvider);
    _applyRemoteName(ref.watch(displayNameProvider).value);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            user?.email ?? (user?.isAnonymous == true ? 'Guest' : 'Account'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (!_applyingName) {
                _nameEdited = true;
              }
            },
            onSubmitted: (_) => _saveName(),
            decoration: const InputDecoration(
              labelText: 'Display name',
              helperText: 'Saved to your FocusFlow profile.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: _savingName ? null : _saveName,
              child: _savingName
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator.adaptive(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Save name'),
            ),
          ),
          const SizedBox(height: 28),
          Text('Default focus length', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 15, label: Text('15m')),
              ButtonSegment(value: 25, label: Text('25m')),
              ButtonSegment(value: 50, label: Text('50m')),
            ],
            selected: {minutes},
            onSelectionChanged: (selection) {
              unawaited(
                ref
                    .read(defaultFocusMinutesProvider.notifier)
                    .setMinutes(selection.first),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Used when you add a task. Stored on this device.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: _signOut,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _deleting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  )
                : Icon(Icons.delete_forever_outlined, color: scheme.error),
            title: Text(
              'Delete my data',
              style: TextStyle(color: scheme.error),
            ),
            onTap: _deleting ? null : _deleteData,
          ),
        ],
      ),
    );
  }
}

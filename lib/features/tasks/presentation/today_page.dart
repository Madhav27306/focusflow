import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_repository.dart';
import '../../focus/data/focus_session_repository.dart';
import '../../focus/domain/streak.dart';
import '../../focus/domain/timer_engine.dart';
import '../../focus/presentation/focus_request.dart';
import '../../settings/data/settings_repository.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  final _titleController = TextEditingController();
  var _focusMinutes = 25;
  var _minutesChosen = false;
  var _adding = false;
  String? _selectedTaskId;

  @override
  void initState() {
    super.initState();
    _focusMinutes = ref.read(defaultFocusMinutesProvider);
    unawaited(ref.read(defaultFocusMinutesProvider.notifier).hydrate());
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final repository = ref.read(taskRepositoryProvider);
    final title = _titleController.text.trim();
    if (repository == null || title.isEmpty || _adding) {
      return;
    }
    setState(() => _adding = true);
    try {
      await repository.addTask(title: title, focusMinutes: _focusMinutes);
      _titleController.clear();
    } on Object {
      _showMessage('Could not add that task.');
    } finally {
      if (mounted) {
        setState(() => _adding = false);
      }
    }
  }

  Future<void> _setDone(Task task, bool done) async {
    final repository = ref.read(taskRepositoryProvider);
    if (repository == null) {
      return;
    }
    try {
      await repository.setDone(task.id, done: done);
    } on Object {
      _showMessage('Could not update that task.');
    }
  }

  Future<void> _delete(String id) async {
    final repository = ref.read(taskRepositoryProvider);
    if (repository == null) {
      return;
    }
    try {
      await repository.deleteTask(id);
    } on Object {
      _showMessage('Could not delete that task.');
    }
  }

  void _openFocus(Task task) {
    ref.read(focusRequestProvider.notifier).open(
      FocusRequest(
        taskId: task.id,
        taskTitle: task.title,
        minutes: TimerEngine.choices.contains(task.focusMinutes)
            ? task.focusMinutes
            : ref.read(defaultFocusMinutesProvider),
      ),
    );
    context.go('/focus');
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
    final tasks = ref.watch(tasksProvider);
    final streak = ref.watch(streakProvider).value ?? Streak.empty;
    final savedName = ref.watch(displayNameProvider).value?.trim();
    final greeting = (savedName != null && savedName.isNotEmpty)
        ? savedName
        : (user?.displayLabel ?? 'there');

    ref.listen<int>(defaultFocusMinutesProvider, (previous, next) {
      if (!_minutesChosen && next != _focusMinutes) {
        setState(() => _focusMinutes = next);
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $greeting',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                _StreakCard(streak: streak),
                const SizedBox(height: 20),
                TextField(
                  controller: _titleController,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _addTask(),
                  decoration: InputDecoration(
                    labelText: 'Add a task',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: 'Add task',
                      onPressed: _adding ? null : _addTask,
                      icon: _adding
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.add),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 15, label: Text('15m')),
                    ButtonSegment(value: 25, label: Text('25m')),
                    ButtonSegment(value: 50, label: Text('50m')),
                  ],
                  selected: {_focusMinutes},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _minutesChosen = true;
                      _focusMinutes = selection.first;
                    });
                  },
                ),
                const SizedBox(height: 4),
                Text(
                  'Focus estimate for the new task',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: tasks.when(
              loading: () => const Center(
                child: CircularProgressIndicator.adaptive(),
              ),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load tasks.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      'No tasks yet. Add one to get started.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                Task? selected;
                for (final task in items) {
                  if (task.id == _selectedTaskId) {
                    selected = task;
                    break;
                  }
                }
                final chosen = selected;
                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final task = items[index];
                          final isSelected = task.id == selected?.id;
                          return Dismissible(
                            key: ValueKey(task.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              color: scheme.errorContainer,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: scheme.onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) {
                              if (_selectedTaskId == task.id) {
                                setState(() => _selectedTaskId = null);
                              }
                              unawaited(_delete(task.id));
                            },
                            child: ListTile(
                              selected: isSelected,
                              onTap: () {
                                setState(() => _selectedTaskId = task.id);
                              },
                              leading: Checkbox.adaptive(
                                value: task.done,
                                onChanged: (value) {
                                  if (value == null) {
                                    return;
                                  }
                                  unawaited(_setDone(task, value));
                                },
                              ),
                              title: Text(
                                task.title,
                                style: task.done
                                    ? theme.textTheme.bodyLarge?.copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        color: scheme.onSurfaceVariant,
                                      )
                                    : null,
                              ),
                              subtitle: Text('${task.focusMinutes}m estimate'),
                              trailing: IconButton(
                                tooltip: 'Focus on ${task.title}',
                                onPressed: () => _openFocus(task),
                                icon: const Icon(Icons.timer_outlined),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        child: FilledButton.icon(
                          onPressed: chosen == null
                              ? null
                              : () => _openFocus(chosen),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Start Focus'),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});

  final Streak streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = streak.currentStreak == 1
        ? '1 day'
        : '${streak.currentStreak} days';

    return Card(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.local_fire_department_outlined, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Streak', style: theme.textTheme.titleMedium),
                  Text(
                    days,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${streak.currentStreak}',
              style: theme.textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }
}

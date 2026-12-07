import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/task_repository.dart';
import '../domain/task.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(taskRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      body: repository == null
          ? const _Message(
              text: 'Sign in to read and write tasks under your account.',
            )
          : _TaskList(tasks: repository.watchTasks()),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({required this.tasks});

  final Stream<List<Task>> tasks;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Task>>(
      stream: tasks,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _Message(text: 'Could not load tasks: ${snapshot.error}');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const _Message(text: 'No tasks yet.');
        }
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final task = items[index];
            return CheckboxListTile(
              value: task.done,
              onChanged: null,
              title: Text(task.title),
            );
          },
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}

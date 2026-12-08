import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/auth/data/auth_repository.dart';
import 'package:focusflow/features/auth/domain/auth_user.dart';
import 'package:focusflow/features/focus/data/focus_session_repository.dart';
import 'package:focusflow/features/focus/domain/streak.dart';
import 'package:focusflow/features/settings/data/settings_repository.dart';
import 'package:focusflow/features/tasks/data/task_repository.dart';
import 'package:focusflow/features/tasks/domain/task.dart';
import 'package:focusflow/features/tasks/presentation/today_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Today adds, completes, and deletes a task', (tester) async {
    SharedPreferences.setMockInitialValues({'default_focus_minutes': 25});
    final tasks = _MemoryTaskStore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream.value(
              const AuthUser(
                uid: 'user-1',
                isAnonymous: false,
                displayName: 'Ada',
                email: 'ada@example.com',
              ),
            ),
          ),
          settingsRepositoryProvider.overrideWith((ref) => null),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          streakProvider.overrideWith((ref) => Stream.value(Streak.empty)),
        ],
        child: const MaterialApp(home: TodayPage()),
      ),
    );
    await tester.pump();

    expect(find.text('Hello, Ada'), findsOneWidget);
    expect(find.text('No tasks yet. Add one to get started.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Write tests');
    await tester.tap(find.byTooltip('Add task'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Write tests'), findsOneWidget);
    expect(find.text('25m estimate'), findsOneWidget);
    expect(_startFocus(tester).onPressed, isNull);

    await tester.tap(find.text('Write tests'));
    await tester.pump();
    expect(_startFocus(tester).onPressed, isNotNull);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(
      tester.widget<Text>(find.text('Write tests')).style?.decoration,
      TextDecoration.lineThrough,
    );

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Write tests'), findsNothing);
    expect(find.text('No tasks yet. Add one to get started.'), findsOneWidget);
  });
}

FilledButton _startFocus(WidgetTester tester) {
  return tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Start Focus'),
  );
}

class _MemoryTaskStore implements TaskStore {
  final _items = <Task>[];
  final _updates = StreamController<List<Task>>.broadcast();
  var _nextId = 0;

  @override
  Stream<List<Task>> watchTasks() async* {
    yield List<Task>.unmodifiable(_items);
    yield* _updates.stream;
  }

  @override
  Future<void> addTask({
    required String title,
    required int focusMinutes,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Task title is required');
    }
    _nextId += 1;
    _items.insert(
      0,
      Task(
        id: 'task-$_nextId',
        title: trimmed,
        createdAt: DateTime.utc(2026, 12, 7),
        done: false,
        focusMinutes: focusMinutes,
      ),
    );
    _updates.add(List<Task>.unmodifiable(_items));
  }

  @override
  Future<void> setDone(String id, {required bool done}) async {
    final index = _items.indexWhere((task) => task.id == id);
    if (index < 0) {
      return;
    }
    final task = _items[index];
    _items[index] = Task(
      id: task.id,
      title: task.title,
      createdAt: task.createdAt,
      done: done,
      focusMinutes: task.focusMinutes,
    );
    _updates.add(List<Task>.unmodifiable(_items));
  }

  @override
  Future<void> deleteTask(String id) async {
    _items.removeWhere((task) => task.id == id);
    _updates.add(List<Task>.unmodifiable(_items));
  }
}

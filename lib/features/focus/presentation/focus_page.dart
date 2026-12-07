import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/focus_session_repository.dart';
import '../domain/timer_engine.dart';
import 'focus_request.dart';
import 'focus_ring.dart';

class FocusPage extends ConsumerWidget {
  const FocusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(focusRequestProvider);
    if (request == null) {
      return const _FocusEmpty();
    }
    return _FocusSession(key: ValueKey(request.id), request: request);
  }
}

class _FocusEmpty extends StatelessWidget {
  const _FocusEmpty();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Focus')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Choose a task on Today, then start a focus session.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _FocusSession extends ConsumerStatefulWidget {
  const _FocusSession({required this.request, super.key});

  final FocusRequest request;

  @override
  ConsumerState<_FocusSession> createState() => _FocusSessionState();
}

class _FocusSessionState extends ConsumerState<_FocusSession> {
  late final TimerEngine _engine;
  late String _sessionId;
  Timer? _ticker;
  var _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _engine = TimerEngine(minutes: widget.request.minutes);
    _sessionId = widget.request.id;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _refresh() {
    final snapshot = _engine.capture();
    if (snapshot.phase == TimerPhase.running ||
        snapshot.phase == TimerPhase.paused) {
      _ticker ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (!mounted) {
          return;
        }
        final next = _engine.capture();
        setState(() {});
        if (next.phase == TimerPhase.completed) {
          _ticker?.cancel();
          unawaited(_finish(next));
        }
      });
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
    if (snapshot.phase == TimerPhase.completed) {
      unawaited(_finish(snapshot));
    }
  }

  Future<void> _finish(TimerSnapshot snapshot) async {
    if (_saving) {
      return;
    }
    final repository = ref.read(focusSessionRepositoryProvider);
    final startedAt = snapshot.startedAt;
    if (repository == null || startedAt == null) {
      setState(() => _saveError = 'Sign in again to save this session.');
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await repository.recordCompletion(
        sessionId: _sessionId,
        taskId: widget.request.taskId,
        taskTitle: widget.request.taskTitle,
        startedAt: startedAt,
        minutes: snapshot.minutes,
      );
      if (!mounted) {
        return;
      }
      ref.read(focusRequestProvider.notifier).clear();
      context.go('/today');
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _saveError = 'Could not save this session.';
      });
    }
  }

  Future<void> _abandon() async {
    final phase = _engine.capture().phase;
    if (phase == TimerPhase.running || phase == TimerPhase.paused) {
      final confirmed = await showAdaptiveDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog.adaptive(
            title: const Text('Abandon session?'),
            content: const Text('This focus session will not be saved.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Keep going'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Abandon'),
              ),
            ],
          );
        },
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }
    _ticker?.cancel();
    _engine.abandon();
    ref.read(focusRequestProvider.notifier).clear();
    context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snapshot = _engine.capture();
    final ready = snapshot.phase == TimerPhase.ready;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _abandon,
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Text(
                widget.request.taskTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              FocusRing(
                progress: snapshot.progress,
                label: formatCountdown(snapshot.remaining),
              ),
              const Spacer(),
              if (ready) ...[
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 15, label: Text('15')),
                    ButtonSegment(value: 25, label: Text('25')),
                    ButtonSegment(value: 50, label: Text('50')),
                  ],
                  selected: {snapshot.minutes},
                  onSelectionChanged: (selection) {
                    _engine.chooseMinutes(selection.first);
                    setState(_refresh);
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Minutes',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    _engine.start();
                    _sessionId = '${widget.request.taskId}-${_engine.startedAt?.microsecondsSinceEpoch}';
                    setState(_refresh);
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start'),
                ),
              ] else if (snapshot.phase == TimerPhase.completed) ...[
                if (_saveError != null) ...[
                  Text(
                    _saveError!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _finish(snapshot),
                    child: const Text('Retry save'),
                  ),
                ] else
                  const CircularProgressIndicator.adaptive(),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: snapshot.phase == TimerPhase.paused
                          ? FilledButton.icon(
                              onPressed: () {
                                _engine.resume();
                                setState(_refresh);
                              },
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Resume'),
                            )
                          : FilledButton.icon(
                              onPressed: () {
                                _engine.pause();
                                setState(_refresh);
                              },
                              icon: const Icon(Icons.pause),
                              label: const Text('Pause'),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _abandon,
                        child: const Text('Abandon'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

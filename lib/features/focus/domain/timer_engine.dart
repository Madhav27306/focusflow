enum TimerPhase { ready, running, paused, completed }

class TimerSnapshot {
  const TimerSnapshot({
    required this.phase,
    required this.minutes,
    required this.remaining,
    required this.progress,
    required this.startedAt,
  });

  final TimerPhase phase;
  final int minutes;
  final Duration remaining;
  final double progress;
  final DateTime? startedAt;
}

/// Countdown based on a target end time so late ticks cannot drift the clock.
class TimerEngine {
  TimerEngine({DateTime Function()? clock, int minutes = 25})
    : _clock = clock ?? DateTime.now,
      minutes = _allowedMinutes(minutes);

  static const choices = [15, 25, 50];

  final DateTime Function() _clock;

  TimerPhase phase = TimerPhase.ready;
  int minutes;
  DateTime? startedAt;
  DateTime? _endsAt;
  Duration? _pausedRemaining;

  void chooseMinutes(int value) {
    if (phase != TimerPhase.ready || !choices.contains(value)) {
      return;
    }
    minutes = value;
  }

  void start() {
    if (phase != TimerPhase.ready) {
      return;
    }
    final now = _clock();
    startedAt = now;
    _endsAt = now.add(Duration(minutes: minutes));
    _pausedRemaining = null;
    phase = TimerPhase.running;
  }

  void pause() {
    if (phase != TimerPhase.running) {
      return;
    }
    final left = _remainingUntil(_clock());
    _endsAt = null;
    if (left == Duration.zero) {
      phase = TimerPhase.completed;
      return;
    }
    _pausedRemaining = left;
    phase = TimerPhase.paused;
  }

  void resume() {
    if (phase != TimerPhase.paused) {
      return;
    }
    final left = _pausedRemaining ?? Duration.zero;
    if (left == Duration.zero) {
      phase = TimerPhase.completed;
      _pausedRemaining = null;
      return;
    }
    _endsAt = _clock().add(left);
    _pausedRemaining = null;
    phase = TimerPhase.running;
  }

  void abandon() {
    phase = TimerPhase.ready;
    startedAt = null;
    _endsAt = null;
    _pausedRemaining = null;
  }

  TimerSnapshot capture() {
    if (phase == TimerPhase.running && _remainingUntil(_clock()) == Duration.zero) {
      phase = TimerPhase.completed;
      _endsAt = null;
    }
    final remaining = _displayedRemaining();
    return TimerSnapshot(
      phase: phase,
      minutes: minutes,
      remaining: remaining,
      progress: _progress(remaining),
      startedAt: startedAt,
    );
  }

  Duration _remainingUntil(DateTime now) {
    final endsAt = _endsAt;
    if (endsAt == null) {
      return Duration.zero;
    }
    final left = endsAt.difference(now);
    if (left <= Duration.zero) {
      return Duration.zero;
    }
    return left;
  }

  Duration _displayedRemaining() {
    return switch (phase) {
      TimerPhase.ready => Duration(minutes: minutes),
      TimerPhase.paused => _pausedRemaining ?? Duration(minutes: minutes),
      TimerPhase.running => _remainingUntil(_clock()),
      TimerPhase.completed => Duration.zero,
    };
  }

  double _progress(Duration remaining) {
    final totalMs = Duration(minutes: minutes).inMilliseconds;
    if (totalMs == 0) {
      return 1;
    }
    final done = totalMs - remaining.inMilliseconds;
    final value = done / totalMs;
    if (value < 0) {
      return 0;
    }
    if (value > 1) {
      return 1;
    }
    return value;
  }
}

int _allowedMinutes(int value) {
  return TimerEngine.choices.contains(value) ? value : 25;
}

String formatCountdown(Duration duration) {
  final seconds = duration.inSeconds;
  final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
  final remainder = (seconds % 60).toString().padLeft(2, '0');
  return '$minutes:$remainder';
}

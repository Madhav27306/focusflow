import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/features/focus/domain/timer_engine.dart';

void main() {
  test('countdown follows the end timestamp instead of tick count', () {
    var now = DateTime(2026, 12, 7, 9);
    final engine = TimerEngine(clock: () => now, minutes: 25);
    engine.start();

    now = now.add(const Duration(seconds: 10));
    final afterTenSeconds = engine.capture();
    expect(
      afterTenSeconds.remaining,
      const Duration(minutes: 24, seconds: 50),
    );
    expect(afterTenSeconds.phase, TimerPhase.running);

    now = now.add(const Duration(minutes: 24, seconds: 50));
    final done = engine.capture();
    expect(done.phase, TimerPhase.completed);
    expect(done.remaining, Duration.zero);
    expect(done.progress, 1);
  });

  test('pause freezes remaining time and resume anchors a new end time', () {
    var now = DateTime(2026, 12, 7, 9);
    final engine = TimerEngine(clock: () => now, minutes: 15);
    engine.start();
    now = now.add(const Duration(minutes: 1));
    engine.pause();

    now = now.add(const Duration(minutes: 30));
    final paused = engine.capture();
    expect(paused.phase, TimerPhase.paused);
    expect(paused.remaining, const Duration(minutes: 14));

    engine.resume();
    now = now.add(const Duration(seconds: 5));
    final resumed = engine.capture();
    expect(resumed.remaining, const Duration(minutes: 13, seconds: 55));
  });

  test('abandon drops the session without completing it', () {
    var now = DateTime(2026, 12, 7, 9);
    final engine = TimerEngine(clock: () => now);
    engine.start();
    engine.abandon();
    final snapshot = engine.capture();
    expect(snapshot.phase, TimerPhase.ready);
    expect(snapshot.startedAt, isNull);
    expect(formatCountdown(snapshot.remaining), '25:00');
  });
}

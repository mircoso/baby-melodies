import 'package:baby_melodies/services/sleep_timer.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts down on wall clock', () {
    fakeAsync((time) {
      final timer = SleepTimer()..start(const Duration(hours: 1));
      time.elapse(const Duration(minutes: 25));
      expect(timer.remaining, const Duration(minutes: 35));
      expect(timer.isExpired, isFalse);
    });
  });

  test('expires even if ticks were missed', () {
    fakeAsync((time) {
      final timer = SleepTimer()..start(const Duration(hours: 1));
      time.elapse(const Duration(hours: 2));
      expect(timer.isExpired, isTrue);
      expect(timer.remaining, Duration.zero);
    });
  });

  test('pause freezes the remaining time', () {
    fakeAsync((time) {
      final timer = SleepTimer()..start(const Duration(hours: 1));
      time.elapse(const Duration(minutes: 10));
      timer.pause();
      time.elapse(const Duration(hours: 5));
      expect(timer.isPaused, isTrue);
      expect(timer.remaining, const Duration(minutes: 50));

      timer.resume();
      time.elapse(const Duration(minutes: 20));
      expect(timer.isRunning, isTrue);
      expect(timer.remaining, const Duration(minutes: 30));
    });
  });

  test('reset clears everything', () {
    final timer = SleepTimer()
      ..start(const Duration(hours: 1))
      ..pause()
      ..reset();
    expect(timer.isRunning, isFalse);
    expect(timer.isPaused, isFalse);
    expect(timer.remaining, Duration.zero);
  });

  test('rejects a non-positive duration', () {
    expect(() => SleepTimer().start(Duration.zero), throwsArgumentError);
  });
}

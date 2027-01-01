import 'package:clock/clock.dart';

/// Countdown based on wall-clock time rather than counted ticks, so it stays
/// accurate even when the OS delays or throttles timers in the background.
class SleepTimer {
  DateTime? _endsAt;
  Duration _remainingWhenPaused = Duration.zero;

  bool get isRunning => _endsAt != null;

  bool get isPaused => _endsAt == null && _remainingWhenPaused > Duration.zero;

  bool get isExpired => isRunning && remaining == Duration.zero;

  Duration get remaining {
    final endsAt = _endsAt;
    if (endsAt != null) {
      final left = endsAt.difference(clock.now());
      return left > Duration.zero ? left : Duration.zero;
    }

    return _remainingWhenPaused;
  }

  void start(Duration duration) {
    if (duration <= Duration.zero) {
      throw ArgumentError.value(duration, 'duration', 'Must be positive.');
    }

    _remainingWhenPaused = Duration.zero;
    _endsAt = clock.now().add(duration);
  }

  void pause() {
    if (!isRunning) {
      return;
    }

    _remainingWhenPaused = remaining;
    _endsAt = null;
  }

  void resume() {
    if (!isPaused) {
      return;
    }

    _endsAt = clock.now().add(_remainingWhenPaused);
    _remainingWhenPaused = Duration.zero;
  }

  void reset() {
    _endsAt = null;
    _remainingWhenPaused = Duration.zero;
  }
}

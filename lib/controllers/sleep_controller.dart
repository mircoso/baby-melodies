import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/melody.dart';
import '../services/melody_catalog.dart';
import '../services/melody_player.dart';
import '../services/shuffle_playlist.dart';
import '../services/sleep_timer.dart';

enum PlaybackStatus { stopped, playing, paused }

class SleepDuration {
  const SleepDuration(this.label, this.length);

  final String label;
  final Duration length;
}

/// Screen state and logic: shuffled melodies until the sleep timer runs out.
class SleepController extends ChangeNotifier {
  SleepController(
    this._player, {
    List<Melody> melodies = melodyCatalog,
    Random? random,
    this._requestPermissions,
  }) : _melodyCount = melodies.length,
       _playlist = ShufflePlaylist(melodies, random: random) {
    _subscriptions = [
      _player.melodyEnded.listen((_) => _onMelodyEnded()),
      _player.melodyFailed.listen((_) => _onMelodyFailed()),
      _player.playingChanged.listen(_onPlayerPlayingChanged),
      _player.stopRequested.listen((_) => stop()),
    ];
  }

  static const durations = [
    SleepDuration('1 ora', Duration(hours: 1)),
    SleepDuration('2 ore', Duration(hours: 2)),
    SleepDuration('3 ore', Duration(hours: 3)),
  ];

  final MelodyPlayer _player;
  final int _melodyCount;
  final ShufflePlaylist<Melody> _playlist;
  final Future<void> Function()? _requestPermissions;
  final SleepTimer _sleepTimer = SleepTimer();
  late final List<StreamSubscription<Object?>> _subscriptions;
  Timer? _ticker;
  int _consecutiveFailures = 0;

  SleepDuration _selectedDuration = durations.first;
  PlaybackStatus _status = PlaybackStatus.stopped;
  String _currentTitle = '';
  Duration _remaining = Duration.zero;

  SleepDuration get selectedDuration => _selectedDuration;

  set selectedDuration(SleepDuration value) {
    if (!isStopped || identical(value, _selectedDuration)) {
      return;
    }

    _selectedDuration = value;
    notifyListeners();
  }

  PlaybackStatus get status => _status;

  bool get isStopped => _status == PlaybackStatus.stopped;

  bool get isPlaying => _status == PlaybackStatus.playing;

  String get currentTitle => _currentTitle;

  Duration get remaining => _remaining;

  String get playPauseText => switch (_status) {
    PlaybackStatus.playing => 'Pausa',
    PlaybackStatus.paused => 'Riprendi',
    PlaybackStatus.stopped => 'Play',
  };

  String get remainingText {
    final value = isStopped ? _selectedDuration.length : _remaining;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.inHours)}:${two(value.inMinutes % 60)}:${two(value.inSeconds % 60)}';
  }

  Future<void> playPause() async {
    switch (_status) {
      case PlaybackStatus.stopped:
        await _requestPermissions?.call();
        if (!isStopped) {
          return;
        }

        _sleepTimer.start(_selectedDuration.length);
        _playlist.reset();
        _consecutiveFailures = 0;
        _status = PlaybackStatus.playing;
        _playNext();
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());

      case PlaybackStatus.playing:
        _sleepTimer.pause();
        _status = PlaybackStatus.paused;
        unawaited(_player.pause());

      case PlaybackStatus.paused:
        _sleepTimer.resume();
        _status = PlaybackStatus.playing;
        unawaited(_player.resume());
    }

    _remaining = _sleepTimer.remaining;
    notifyListeners();
  }

  void stop() {
    if (isStopped) {
      return;
    }

    _ticker?.cancel();
    _ticker = null;
    _sleepTimer.reset();
    _status = PlaybackStatus.stopped;
    _currentTitle = '';
    _remaining = Duration.zero;
    unawaited(_player.stop());
    notifyListeners();
  }

  void _playNext() {
    final melody = _playlist.next();
    _currentTitle = melody.title;
    unawaited(_player.playMelody(melody));
  }

  void _onTick() {
    _remaining = _sleepTimer.remaining;
    if (_sleepTimer.isExpired) {
      stop();
      return;
    }

    notifyListeners();
  }

  void _onMelodyEnded() {
    _consecutiveFailures = 0;
    if (isStopped) {
      return;
    }

    // Browsers may suspend timers while the screen is locked: never start
    // another melody once the time is up, even if no tick noticed it.
    if (_sleepTimer.isExpired) {
      stop();
      return;
    }

    // A melody cannot reach its end while the user has it paused, so a
    // paused state here is the player's own end-of-media transition.
    if (_status == PlaybackStatus.paused) {
      _sleepTimer.resume();
      _status = PlaybackStatus.playing;
    }

    _playNext();
    _remaining = _sleepTimer.remaining;
    notifyListeners();
  }

  /// Keeps UI and timer in sync with pauses started outside the app.
  void _onPlayerPlayingChanged(bool playing) {
    if (playing && _status == PlaybackStatus.paused) {
      _sleepTimer.resume();
      _status = PlaybackStatus.playing;
    } else if (!playing && _status == PlaybackStatus.playing) {
      _sleepTimer.pause();
      _status = PlaybackStatus.paused;
    } else {
      return;
    }

    _remaining = _sleepTimer.remaining;
    notifyListeners();
  }

  void _onMelodyFailed() {
    // Skip a broken file, but give up if nothing in the catalog plays.
    if (_status != PlaybackStatus.playing || ++_consecutiveFailures >= _melodyCount) {
      stop();
      return;
    }

    _playNext();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }

    super.dispose();
  }
}

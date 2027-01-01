import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/melody.dart';
import '../services/melody_catalog.dart';
import '../services/melody_player.dart';
import '../services/noise_catalog.dart';
import '../services/shuffle_playlist.dart';
import '../services/sleep_timer.dart';

enum PlaybackStatus { stopped, playing, paused }

/// What to fall asleep to.
enum Sound { music, noise }

/// Screen state and logic: shuffled melodies or noises until the sleep timer runs out.
class SleepController extends ChangeNotifier {
  SleepController(
    this._player, {
    List<Melody> melodies = melodyCatalog,
    List<Melody> noises = noiseCatalog,
    Random? random,
    this._requestPermissions,
  }) : _sizes = {Sound.music: melodies.length, Sound.noise: noises.length},
       _playlists = {
         Sound.music: ShufflePlaylist(melodies, random: random),
         Sound.noise: ShufflePlaylist(noises, random: random),
       } {
    _subscriptions = [
      _player.melodyEnded.listen((_) => _onMelodyEnded()),
      _player.melodyFailed.listen((_) => _onMelodyFailed()),
      _player.playingChanged.listen(_onPlayerPlayingChanged),
      _player.stopRequested.listen((_) => stop()),
    ];
  }

  static const durations = [Duration(hours: 1), Duration(hours: 2), Duration(hours: 3)];

  final MelodyPlayer _player;
  final Map<Sound, int> _sizes;
  final Map<Sound, ShufflePlaylist<Melody>> _playlists;
  final Future<void> Function()? _requestPermissions;
  final SleepTimer _sleepTimer = SleepTimer();
  late final List<StreamSubscription<Object?>> _subscriptions;
  Timer? _ticker;
  int _consecutiveFailures = 0;

  Sound _sound = Sound.music;
  Duration _selectedDuration = durations.first;
  PlaybackStatus _status = PlaybackStatus.stopped;
  Melody? _current;
  Duration _remaining = Duration.zero;

  Sound get sound => _sound;

  set sound(Sound value) {
    if (!isStopped || value == _sound) {
      return;
    }

    _sound = value;
    notifyListeners();
  }

  Duration get selectedDuration => _selectedDuration;

  set selectedDuration(Duration value) {
    if (!isStopped || value == _selectedDuration) {
      return;
    }

    _selectedDuration = value;
    notifyListeners();
  }

  PlaybackStatus get status => _status;

  bool get isStopped => _status == PlaybackStatus.stopped;

  bool get isPlaying => _status == PlaybackStatus.playing;

  /// The melody or noise being played, if any.
  Melody? get current => _current;

  Duration get remaining => _remaining;

  String get remainingText {
    final value = isStopped ? _selectedDuration : _remaining;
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

        _sleepTimer.start(_selectedDuration);
        _playlists[_sound]!.reset();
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
    _current = null;
    _remaining = Duration.zero;
    unawaited(_player.stop());
    notifyListeners();
  }

  void _playNext() {
    final melody = _playlists[_sound]!.next();
    _current = melody;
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
    if (_status != PlaybackStatus.playing || ++_consecutiveFailures >= _sizes[_sound]!) {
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

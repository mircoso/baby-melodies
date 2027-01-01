import '../models/melody.dart';

/// Plays one melody at a time and reports what happens to it.
///
/// Implemented by [BabyAudioHandler] on devices and by a fake in tests.
abstract interface class MelodyPlayer {
  /// The current melody played to the end.
  Stream<void> get melodyEnded;

  /// The current melody could not be loaded or played.
  Stream<String> get melodyFailed;

  /// Playback started or paused, including from the notification or the lock screen.
  Stream<bool> get playingChanged;

  /// Playback was stopped from outside the app, for example from the notification.
  Stream<void> get stopRequested;

  Future<void> playMelody(Melody melody);

  Future<void> pause();

  Future<void> resume();

  /// Stops playback and removes the media notification.
  Future<void> stop();
}

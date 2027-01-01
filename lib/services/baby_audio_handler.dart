import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show basicLocaleListResolution;
import 'package:just_audio/just_audio.dart';

import '../l10n/app_localizations.dart';
import '../models/melody.dart';
import 'melody_player.dart';

/// Plays melodies with just_audio and publishes them through audio_service,
/// which provides background playback (Android foreground service, iOS audio
/// session) and the notification / lock-screen controls.
///
/// While playing, audio_service keeps the foreground service alive; [stop]
/// moves the state to idle, which stops the service and removes the notification.
class BabyAudioHandler extends BaseAudioHandler implements MelodyPlayer {
  BabyAudioHandler() {
    _player.playbackEventStream.listen(
      (_) => _broadcastState(),
      onError: (Object error, StackTrace _) => _failed.add(error.toString()),
    );
    _player.playingStream.listen((playing) {
      _playing.add(playing);
      _broadcastState();
    });
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _ended.add(null);
      }
    });
  }

  final AudioPlayer _player = AudioPlayer();
  final _ended = StreamController<void>.broadcast();
  final _failed = StreamController<String>.broadcast();
  final _playing = StreamController<bool>.broadcast();
  final _stopRequested = StreamController<void>.broadcast();

  @override
  Stream<void> get melodyEnded => _ended.stream;

  @override
  Stream<String> get melodyFailed => _failed.stream;

  @override
  Stream<bool> get playingChanged => _playing.stream.distinct();

  @override
  Stream<void> get stopRequested => _stopRequested.stream;

  /// The notification has no BuildContext to read the app's language from.
  String get _languageCode => basicLocaleListResolution(
    PlatformDispatcher.instance.locales,
    AppLocalizations.supportedLocales,
  ).languageCode;

  @override
  Future<void> playMelody(Melody melody) async {
    mediaItem.add(
      MediaItem(id: melody.fileName, title: melody.titleIn(_languageCode), artist: 'Baby Melodies'),
    );
    try {
      final duration = kIsWeb
          // setAsset would turn the whole file into a data: URL, which is heavy
          // and blocked by the Content-Security-Policy in web/_headers.
          ? await _player.setUrl(Uri.base.resolve('assets/${melody.assetPath}').toString())
          : await _player.setAsset(melody.assetPath);
      if (duration != null) {
        mediaItem.add(mediaItem.value!.copyWith(duration: duration));
      }
    } on Exception catch (error) {
      _failed.add(error.toString());
      return;
    }

    // The returned future completes only when playback pauses or stops.
    unawaited(_player.play());
  }

  /// Called by the app and by the notification / lock-screen play button.
  @override
  Future<void> play() => _player.play();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    mediaItem.add(null);
    playbackState.add(
      playbackState.value.copyWith(
        processingState: AudioProcessingState.idle,
        playing: false,
        controls: const [],
      ),
    );
    // Lets the app react when the stop comes from the notification; the app
    // ignores it when it initiated the stop itself.
    _stopRequested.add(null);
    await super.stop();
  }

  void _broadcastState() {
    final playing = _player.playing;
    final processingState = switch (_player.processingState) {
      ProcessingState.idle => AudioProcessingState.idle,
      ProcessingState.loading => AudioProcessingState.loading,
      ProcessingState.buffering => AudioProcessingState.buffering,
      ProcessingState.ready => AudioProcessingState.ready,
      ProcessingState.completed => AudioProcessingState.completed,
    };

    // After stop() the player reports idle: keep the notification removed.
    if (processingState == AudioProcessingState.idle && mediaItem.value == null) {
      return;
    }

    playbackState.add(
      playbackState.value.copyWith(
        controls: [if (playing) MediaControl.pause else MediaControl.play, MediaControl.stop],
        androidCompactActionIndices: const [0, 1],
        processingState: processingState,
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
      ),
    );
  }
}

import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:just_audio_web/just_audio_web.dart';

/// just_audio_web 0.4.16 caches the playlist by id, and just_audio 0.10 always
/// uses the same id: from the second melody on, the first one played again.
///
/// Call before creating the player.
void applyWebAudioFix() => JustAudioPlatform.instance = _UncachedPlugin();

class _UncachedPlugin extends JustAudioPlugin {
  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async =>
      players[request.id] = _UncachedPlayer(id: request.id);
}

class _UncachedPlayer extends Html5AudioPlayer {
  _UncachedPlayer({required super.id});

  @override
  AudioSourcePlayer getAudioSource(AudioSourceMessage audioSourceMessage) =>
      decodeAudioSource(audioSourceMessage);
}

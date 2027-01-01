import 'dart:async';

import 'package:baby_melodies/models/melody.dart';
import 'package:baby_melodies/services/melody_player.dart';

class FakeMelodyPlayer implements MelodyPlayer {
  final played = <Melody>[];
  String? lastCall;

  final _ended = StreamController<void>.broadcast(sync: true);
  final _failed = StreamController<String>.broadcast(sync: true);
  final _playing = StreamController<bool>.broadcast(sync: true);
  final _stopRequested = StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get melodyEnded => _ended.stream;

  @override
  Stream<String> get melodyFailed => _failed.stream;

  @override
  Stream<bool> get playingChanged => _playing.stream;

  @override
  Stream<void> get stopRequested => _stopRequested.stream;

  @override
  Future<void> playMelody(Melody melody) async {
    played.add(melody);
    lastCall = 'playMelody';
  }

  @override
  Future<void> pause() async => lastCall = 'pause';

  @override
  Future<void> resume() async => lastCall = 'resume';

  @override
  Future<void> stop() async => lastCall = 'stop';

  void end() => _ended.add(null);

  void fail() => _failed.add('broken');

  void externallyPlaying(bool playing) => _playing.add(playing);

  void stopFromNotification() => _stopRequested.add(null);
}

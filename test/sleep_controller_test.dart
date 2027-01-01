import 'dart:math';

import 'package:baby_melodies/controllers/sleep_controller.dart';
import 'package:baby_melodies/services/melody_catalog.dart';
import 'package:baby_melodies/services/noise_catalog.dart';
import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeMelodyPlayer player;
  late int permissionRequests;

  SleepController createController() => SleepController(
    player,
    random: Random(7),
    requestPermissions: () async => permissionRequests++,
  );

  /// Runs [body] in fake time, with a fresh controller.
  void run(void Function(SleepController controller, FakeAsync time) body) {
    fakeAsync((time) {
      final controller = createController();
      body(controller, time);
      controller.dispose();
    });
  }

  /// Taps Play/Pause and lets the permission request complete.
  void tap(SleepController controller, FakeAsync time) {
    controller.playPause();
    time.flushMicrotasks();
  }

  setUp(() {
    player = FakeMelodyPlayer();
    permissionRequests = 0;
  });

  test('starts stopped with one hour selected', () {
    final controller = createController();
    expect(controller.status, PlaybackStatus.stopped);
    expect(controller.selectedDuration, const Duration(hours: 1));
    expect(controller.remainingText, '01:00:00');
    expect(controller.status, PlaybackStatus.stopped);
  });

  test('selected duration is shown while stopped', () {
    final controller = createController()..selectedDuration = SleepController.durations[2];
    expect(controller.remainingText, '03:00:00');
  });

  test('play starts a melody and the countdown', () {
    run((controller, time) {
      tap(controller, time);
      expect(controller.status, PlaybackStatus.playing);
      expect(player.played, hasLength(1));
      expect(controller.current, player.played.single);
      expect(controller.status, PlaybackStatus.playing);

      time.elapse(const Duration(minutes: 1));
      expect(controller.remainingText, '00:59:00');
    });
  });

  test('duration cannot change while playing', () {
    run((controller, time) {
      tap(controller, time);
      controller.selectedDuration = SleepController.durations[2];
      expect(controller.selectedDuration, SleepController.durations[0]);
    });
  });

  test('noise option plays only noises, all of them in turn', () {
    run((controller, time) {
      controller.sound = Sound.noise;
      tap(controller, time);
      for (var i = 1; i < noiseCatalog.length; i++) {
        player.end();
      }
      expect(player.played.toSet(), noiseCatalog.where((noise) => !noise.optional).toSet());
    });
  });

  test('optional noises play only once added', () {
    final saved = <Set<String>>[];
    fakeAsync((time) {
      final controller = SleepController(player, onExtraNoisesChanged: saved.add)
        ..sound = Sound.noise;
      final extra = controller.optionalNoises.first;
      controller.setAdded(extra, true);
      tap(controller, time);
      for (var i = 1; i < noiseCatalog.length; i++) {
        player.end();
      }
      expect(player.played, contains(extra));
      expect(player.played, isNot(contains(controller.optionalNoises.last)));

      controller.setAdded(extra, false);
      expect(controller.isAdded(extra), isTrue, reason: 'locked while playing');
      controller.dispose();
    });
    expect(saved, [
      {noiseCatalog.firstWhere((noise) => noise.optional).fileName},
    ]);
  });

  test('sound cannot change while playing', () {
    run((controller, time) {
      tap(controller, time);
      controller.sound = Sound.noise;
      expect(controller.sound, Sound.music);
    });
  });

  test('next melody starts when one ends', () {
    run((controller, time) {
      tap(controller, time);
      player.end();
      expect(player.played, hasLength(2));
      expect(player.played[1], isNot(player.played[0]));
    });
  });

  test('pause and resume drive player and timer', () {
    run((controller, time) {
      tap(controller, time);
      time.elapse(const Duration(minutes: 10));
      tap(controller, time);
      expect(controller.status, PlaybackStatus.paused);
      expect(player.lastCall, 'pause');
      expect(controller.status, PlaybackStatus.paused);

      time.elapse(const Duration(hours: 1));
      expect(controller.remainingText, '00:50:00');

      tap(controller, time);
      expect(controller.status, PlaybackStatus.playing);
      expect(player.lastCall, 'resume');
    });
  });

  test('stops by itself when time is up', () {
    run((controller, time) {
      tap(controller, time);
      time.elapse(const Duration(minutes: 61));
      expect(controller.status, PlaybackStatus.stopped);
      expect(player.lastCall, 'stop');
      expect(controller.current, isNull);
      expect(time.periodicTimerCount, 0);
    });
  });

  test('stop before play does nothing', () {
    // Regression: the Xamarin Android version crashed on STOP/PAUSE before PLAY.
    final controller = createController()..stop();
    expect(controller.status, PlaybackStatus.stopped);
    expect(player.lastCall, isNull);
  });

  test('failed melody is skipped', () {
    run((controller, time) {
      tap(controller, time);
      player.fail();
      expect(controller.status, PlaybackStatus.playing);
      expect(player.played, hasLength(2));
    });
  });

  test('gives up when nothing can be played', () {
    run((controller, time) {
      tap(controller, time);
      for (var i = 0; i < melodyCatalog.length; i++) {
        player.fail();
      }

      expect(controller.status, PlaybackStatus.stopped);
    });
  });

  test('permissions are requested on play', () {
    run((controller, time) {
      tap(controller, time);
      expect(permissionRequests, 1);
    });
  });

  test('pause from lock screen pauses ui and timer', () {
    run((controller, time) {
      tap(controller, time);
      time.elapse(const Duration(minutes: 10));
      player.externallyPlaying(false);
      time.elapse(const Duration(minutes: 30));
      expect(controller.status, PlaybackStatus.paused);
      expect(controller.status, PlaybackStatus.paused);
      expect(controller.remainingText, '00:50:00');
    });
  });

  test('resume from lock screen resumes ui and timer', () {
    run((controller, time) {
      tap(controller, time);
      tap(controller, time);
      player.externallyPlaying(true);
      time.elapse(const Duration(minutes: 5));
      expect(controller.status, PlaybackStatus.playing);
      expect(controller.remainingText, '00:55:00');
    });
  });

  test('own pause echoed by player changes nothing', () {
    run((controller, time) {
      tap(controller, time);
      tap(controller, time);
      player.externallyPlaying(false);
      expect(controller.status, PlaybackStatus.paused);
    });
  });

  test('player pausing at end of melody still moves to the next', () {
    // The player may report paused just before the end event; playback must go on.
    run((controller, time) {
      tap(controller, time);
      player
        ..externallyPlaying(false)
        ..end();
      expect(controller.status, PlaybackStatus.playing);
      expect(player.played, hasLength(2));
    });
  });

  test('player events after stop are ignored', () {
    run((controller, time) {
      tap(controller, time);
      controller.stop();
      player
        ..externallyPlaying(true)
        ..end();
      expect(controller.status, PlaybackStatus.stopped);
      expect(player.played, hasLength(1));
    });
  });

  test('no new melody starts after the time is up, even without ticks', () {
    var now = DateTime(2027);
    withClock(Clock(() => now), () {
      fakeAsync((time) {
        final controller = withClock(Clock(() => now), createController);
        withClock(Clock(() => now), () {
          tap(controller, time);
          now = now.add(const Duration(hours: 2));
          player.end();
        });
        expect(controller.status, PlaybackStatus.stopped);
        expect(player.played, hasLength(1));
        controller.dispose();
      });
    });
  });

  test('stop from the notification stops the app', () {
    run((controller, time) {
      tap(controller, time);
      player.stopFromNotification();
      expect(controller.status, PlaybackStatus.stopped);
      expect(time.periodicTimerCount, 0);
    });
  });
}

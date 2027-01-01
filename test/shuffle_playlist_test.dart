import 'dart:io';
import 'dart:math';

import 'package:baby_melodies/services/melody_catalog.dart';
import 'package:baby_melodies/services/noise_catalog.dart';
import 'package:baby_melodies/services/shuffle_playlist.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every item plays once per round', () {
    final items = List.generate(27, (i) => i);
    final playlist = ShufflePlaylist(items, random: Random(42));

    for (var round = 0; round < 5; round++) {
      final played = List.generate(items.length, (_) => playlist.next())..sort();
      expect(played, items);
    }
  });

  test('same item never plays twice in a row across rounds', () {
    for (var seed = 0; seed < 200; seed++) {
      final playlist = ShufflePlaylist([1, 2, 3], random: Random(seed));
      var previous = playlist.next();
      for (var i = 0; i < 30; i++) {
        final current = playlist.next();
        expect(current, isNot(previous));
        previous = current;
      }
    }
  });

  test('last item of the list can be picked', () {
    // Regression: the Xamarin version used Next(count - 1) and never picked the last song.
    final playlist = ShufflePlaylist(List.generate(10, (i) => i), random: Random(1));
    expect(List.generate(10, (_) => playlist.next()), contains(9));
  });

  test('single item playlist repeats it', () {
    final playlist = ShufflePlaylist(['solo']);
    expect(playlist.next(), 'solo');
    expect(playlist.next(), 'solo');
  });

  test('empty playlist is rejected', () {
    expect(() => ShufflePlaylist(<int>[]), throwsArgumentError);
  });

  test('catalog has unique files', () {
    final files = melodyCatalog.map((m) => m.fileName.toLowerCase()).toList();
    expect(files, isNotEmpty);
    expect(files.toSet(), hasLength(files.length));
  });

  test('every catalog file exists', () {
    for (final melody in [...melodyCatalog, ...noiseCatalog]) {
      expect(File(melody.assetPath).existsSync(), isTrue, reason: 'Missing ${melody.fileName}');
    }
  });
}

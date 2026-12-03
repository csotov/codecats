import 'dart:io';

import 'package:codecats/data/cats.dart';
import 'package:codecats/data/christmas.dart';
import 'package:codecats/services/sfx.dart';
import 'package:codecats/services/songs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every non-boss Christmas level and the Taller has its own carol', () {
    final keys = [
      'taller',
      for (final lv in kChristmasLevels)
        if (!lv.boss) lv.id,
    ];
    for (final k in keys) {
      expect(kCarols.containsKey(k), isTrue, reason: k);
    }
    final melodies = {for (final k in keys) kCarols[k]!.melody};
    expect(melodies.length, keys.length);
  });

  test('carols synthesize into short WAV loops', () {
    for (final k in kCarols.keys) {
      final wav = synthCarol(k);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF', reason: k);
      final secs = (wav.length - 44) / 2 / 22050;
      expect(secs, inInclusiveRange(8, 60), reason: k);
      expect(carolNotes(kCarols[k]!).where((n) => n.$1 != null), isNotEmpty);
    }
  });

  test('Christmas cats are real clips shipped with the app', () {
    final xmas = kCats.where((c) => c.trigger == CatTrigger.christmasN);
    expect(xmas.length, 5);
    for (final c in xmas) {
      expect(File(c.file).existsSync(), isTrue, reason: c.file);
      expect(c.need, inInclusiveRange(1, kChristmasLevels.length));
    }
  });

  test('in the Christmas season every screen plays a carol', () async {
    Sfx.clock = () => DateTime(2026, 12, 2);
    addTearDown(() => Sfx.clock = DateTime.now);
    await Sfx.menu();
    expect(Sfx.currentTrack, 'carol:taller');
    await Sfx.battle();
    expect(Sfx.currentTrack, startsWith('carol:'));
    await Sfx.cozy();
    expect(Sfx.currentTrack, startsWith('carol:'));
    await Sfx.level('w14', 2);
    expect(Sfx.currentTrack, startsWith('carol:'));
    await Sfx.boss('w3');
    expect(Sfx.currentTrack, 'boss:boss_xmas.mp3');
    Sfx.clock = () => DateTime(2027, 2, 1);
    await Sfx.menu();
    expect(Sfx.currentTrack, 'menu');
    await Sfx.boss('w3');
    expect(Sfx.currentTrack, 'boss:boss_w3.mp3');
  });
}

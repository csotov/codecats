import 'dart:io';

import 'package:codecats/data/cats.dart';
import 'package:codecats/data/christmas.dart';
import 'package:codecats/data/halloween.dart';
import 'package:codecats/data/worlds.dart';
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
    Sfx.clock = () => DateTime(2027, 2, 1);
    await Sfx.menu();
    expect(Sfx.currentTrack, 'menu');
  });

  test('every actual boss plays a distinct song inside and outside the season',
      () async {
    addTearDown(() => Sfx.clock = DateTime.now);
    for (final festive in [true, false]) {
      Sfx.clock = () => DateTime(2027, 1, festive ? 6 : 7);
      final songs = <String>{};
      for (final (world, level) in [
        for (final w in kWorlds)
          for (final l in w.levels.where((l) => l.boss)) (w.id, l),
        for (final l in kHalloweenLevels.where((l) => l.boss)) ('hw', l),
      ]) {
        await Sfx.boss(level.id);
        final key = Sfx.currentTrack;
        if (festive) {
          expect(key, startsWith('bossCarol:'), reason: level.id);
          final carol = kCarols[key.split(':').last]!;
          expect(songs.add(carol.nameEn), isTrue, reason: level.id);
        } else {
          expect(key, 'boss:boss_$world.mp3');
          expect(File('assets/music/boss_$world.mp3').existsSync(), isTrue);
          expect(songs.add(key), isTrue);
        }
      }
      for (final l in kChristmasLevels.where((l) => l.boss)) {
        final (file, title) = {
          'xmas5': ('boss_xmas.mp3', 'Jingle Bells'),
          'xmas10': ('boss_xmas10.mp3', 'Carol of the Bells'),
        }[l.id]!;
        await Sfx.boss(l.id);
        expect(Sfx.currentTrack, 'boss:$file');
        expect(File('assets/music/$file').existsSync(), isTrue);
        expect(songs.add(title), isTrue);
      }
      expect(songs.length, kWorlds.length + 3);
    }
  });

  test('approaching a boss from the same carol switches to a combat mix',
      () async {
    Sfx.clock = () => DateTime(2026, 12, 2);
    addTearDown(() => Sfx.clock = DateTime.now);
    await Sfx.battle();
    expect(Sfx.currentTrack, 'carol:xmas1');
    await Sfx.boss(kWorlds.first.levels.firstWhere((l) => l.boss).id);
    expect(Sfx.currentTrack, 'bossCarol:xmas1');
    expect(synthCarol('xmas1', boss: true).length,
        lessThan(synthCarol('xmas1').length));
  });
}

import 'dart:io';
import 'dart:math';

import 'package:codecats/data/claw.dart';
import 'package:codecats/data/claw_levels.dart';
import 'package:codecats/data/worlds.dart';
import 'package:codecats/engine/judge.dart';
import 'package:codecats/services/claw.dart';
import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/claw_screen.dart';
import 'package:codecats/ui/claw_sticker.dart';
import 'package:codecats/ui/level_screen.dart';
import 'package:codecats/ui/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'claw_refs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.ensureLoaded();
  });
  setUp(() => Progress.instance.reset());

  test('data is consistent', () {
    for (final t in kClawTopics) {
      final qs = kClawQuestions[t.id]!;
      expect(qs.length, greaterThanOrEqualTo(3), reason: t.id);
      for (final q in qs) {
        expect(q.right, lessThan(q.options.length));
      }
    }
    expect(kClawRecipes.map((r) => r.levelId), kClawLevels.map((l) => l.id));
    for (final r in kClawRecipes) {
      expect(levelById(r.levelId), isNotNull);
      expect(clawCat(r.cat).legend, isTrue);
      r.needs.keys.forEach(clawTopic);
      expect(autoRemoteJudge(levelById(r.levelId)!), isTrue);
    }
    expect(kClawCats.where((c) => c.legend).length, kClawRecipes.length);
  });

  test('three free pulls a day, then earned ones', () {
    final c = Claw({});
    final rnd = Random(1);
    expect(c.available(10), 3);
    for (var i = 0; i < 3; i++) {
      expect(c.pull(rnd, day: 10, worlds: 3), isNotNull);
    }
    expect(c.pull(rnd, day: 10, worlds: 3), isNull);
    c.earn(2);
    expect(c.available(10), 2);
    expect(c.pull(rnd, day: 10, worlds: 3), isNotNull);
    expect(c.available(10), 1);
    expect(c.available(11), 4);
  });

  test('every pull gives a piece of a known topic and shows what it won', () {
    final c = Claw({});
    final rnd = Random(2);
    c.earn(2000);
    final kinds = <ClawKind, int>{};
    for (var i = 0; i < 2000; i++) {
      final before = {for (final t in kClawTopics) t.id: c.pieces(t.id)};
      final r = c.pull(rnd, day: 1, worlds: 3)!;
      kinds[r.kind] = (kinds[r.kind] ?? 0) + 1;
      expect(clawTopic(r.topic).world, lessThanOrEqualTo(3));
      expect(c.pieces(r.topic), before[r.topic]! + r.pieces);
      expect(r.pieces, greaterThanOrEqualTo(1));
      switch (r.kind) {
        case ClawKind.cat:
          expect(r.reels, ['cat', 'cat', 'cat']);
        case ClawKind.triple:
          expect(r.reels.toSet(), {r.topic});
        case ClawKind.pair:
          expect(r.reels.where((x) => x == r.topic).length, 2);
        case ClawKind.single:
          expect(r.reels.toSet().length, 3);
      }
    }
    expect(kinds[ClawKind.triple]! / 2000, closeTo(0.11, 0.03));
    expect(kinds[ClawKind.pair]! / 2000, closeTo(0.35, 0.04));
    expect(kinds[ClawKind.cat]! / 2000, closeTo(0.06, 0.03));
  });

  test('a cat is never further than 30 pulls away', () {
    for (var seed = 0; seed < 30; seed++) {
      final c = Claw({});
      final rnd = Random(seed);
      c.earn(400);
      var gap = 0;
      for (var i = 0; i < 400; i++) {
        expect(c.untilCat, Claw.kPity - gap);
        final r = c.pull(rnd, day: 1, worlds: 5)!;
        gap = r.kind == ClawKind.cat ? 0 : gap + 1;
        expect(gap, lessThan(Claw.kPity));
      }
    }
  });

  test('new cats come before repeats; repeats pay extra pulls', () {
    final c = Claw({});
    final rnd = Random(5);
    c.earn(100000);
    final reel = kClawCats.where((x) => !x.legend).length;
    var seen = 0;
    while (seen < reel) {
      final r = c.pull(rnd, day: 1, worlds: 2)!;
      if (r.kind != ClawKind.cat) continue;
      expect(r.newCat, isTrue);
      expect(clawCat(r.cat!).legend, isFalse);
      seen++;
    }
    ClawPull r;
    do {
      final t = c.tickets;
      r = c.pull(rnd, day: 1, worlds: 2)!;
      if (r.kind == ClawKind.cat) expect(c.tickets, t - 1 + Claw.kDupPulls);
    } while (r.kind != ClawKind.cat);
    expect(r.newCat, isFalse);
  });

  test('golden piece only after a right answer', () {
    final c = Claw({});
    c.answer('for', false);
    expect(c.pieces('for'), 0);
    c.answer('for', true);
    expect(c.pieces('for'), Claw.kGolden - 1);
    expect(c.golden('for'), 1);
  });

  test('forging spends the pieces once and opens the recipe', () {
    final c = Claw({});
    final r = kClawRecipes.first;
    expect(c.canForge(r), isFalse);
    expect(c.forge(r), isFalse);
    c.m['claw_p_for'] = [4, 0];
    c.m['claw_p_if'] = [3, 0];
    expect(c.target(3), r);
    expect(c.forge(r), isTrue);
    expect(c.pieces('for'), 1);
    expect(c.pieces('if'), 0);
    expect(c.forged(r), isTrue);
    expect(c.forge(r), isFalse);
    expect(c.target(3), kClawRecipes[1]);
    expect(Claw.known(kClawRecipes[2], 3), isFalse);
  });

  test('free pulls survive the cloud max-merge across days', () {
    final m = <String, List<int>>{};
    final c = Claw(m), rnd = Random(1);
    for (var i = 0; i < 3; i++) {
      c.pull(rnd, day: 10, worlds: 3);
    }
    final cloud = {
      for (final e in m.entries) e.key: [...e.value]
    };
    c.pull(rnd, day: 11, worlds: 3);
    cloud.forEach((k, v) {
      final mine = m[k] ??= [0, 0];
      for (var i = 0; i < v.length; i++) {
        if (v[i] > mine[i]) mine[i] = v[i];
      }
    });
    expect(c.freeLeft(11), 2);
  });

  test('English has every option translated or in code', () {
    for (final q in kClawQuestions.values.expand((q) => q)) {
      for (final o in q.options) {
        if (RegExp(r'[áéíóúñ¿]| (que|pasos|el|la|los) ').hasMatch(' $o ')) {
          expect(kClawOptionEn, contains(o));
        }
      }
    }
  });

  test('pulls are earned by new and notebook wins, not replays', () async {
    final p = Progress.instance;
    final id = kWorlds.first.levels.first.id;
    final t = p.claw.tickets;
    p.recordSolve(id, 100, 3);
    expect(p.claw.tickets, t + Claw.kWinPulls);
    p.recordSolve(id, 100, 3);
    expect(p.claw.tickets, t + Claw.kWinPulls);
    p.recordSolve(id, 100, 3, notebook: true);
    expect(p.claw.tickets, t + Claw.kWinPulls);
    p.recordFail(id);
    p.recordSolve(id, 100, 3, notebook: true);
    expect(p.claw.tickets, t + Claw.kWinPulls + Claw.kNotebookPulls);
    // Sending it again completes no review.
    p.recordSolve(id, 100, 3, notebook: true);
    expect(p.claw.tickets, t + Claw.kWinPulls + Claw.kNotebookPulls);
    p.recordFail('claw1');
    p.recordSolve('claw1', 300, 3, notebook: true);
    expect(p.claw.tickets,
        t + Claw.kWinPulls + Claw.kNotebookPulls + Claw.kLegendPulls);
    await p.reset();
    expect(p.claw.tickets, 0);
    expect(p.claw.pulls, 0);
  });

  testWidgets('pulling shows the result and uses up a pull', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        MaterialApp(home: ClawScreen(rnd: Random(3), instant: true)));
    expect(find.textContaining('· 3'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('claw-pull')));
      await tester.pump();
      if (find.byType(AlertDialog).evaluate().isNotEmpty) {
        final opt = find.byKey(const ValueKey('claw-opt-0'));
        if (opt.evaluate().isNotEmpty) {
          await tester.tap(opt);
          await tester.pump();
        }
        await tester.tap(find.byType(FilledButton).last);
        for (var k = 0; k < 10; k++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      expect(find.byKey(const ValueKey('claw-result')), findsOneWidget);
    }
    expect(Progress.instance.claw.pulls, 3);
    expect(find.text('SIN TIRADAS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('map sticker opens the claw screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const MapScreen(),
    ));
    await tester.pumpAndSettle();
    final sticker = find.byKey(const ValueKey('claw-sticker'));
    expect(sticker, findsOneWidget);
    await tester.tap(sticker);
    await tester.pumpAndSettle();
    expect(find.byType(ClawScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sticker is static with reduced motion and no idle frames',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const Scaffold(body: ClawCatSticker(height: 128)),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNWidgets(2));
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pump(const Duration(seconds: 5));
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test('reference solutions pass every legendary test (g++)', () async {
    if (Process.runSync('which', ['g++']).exitCode != 0) return;
    final dir = Directory.systemTemp.createTempSync('claw');
    for (final lv in kClawLevels) {
      final src = File('${dir.path}/${lv.id}.cpp')
        ..writeAsStringSync(kClawRefs[lv.id]!);
      final bin = '${dir.path}/${lv.id}';
      final c =
          Process.runSync('g++', ['-O1', '-std=c++17', '-o', bin, src.path]);
      expect(c.exitCode, 0, reason: '${lv.id}\n${c.stderr}');
      for (final t in lv.allTests) {
        final p = await Process.start(bin, []);
        p.stdin.write(t.input);
        await p.stdin.close();
        final out =
            await p.stdout.transform(const SystemEncoding().decoder).join();
        await p.exitCode;
        expect(outputsMatch(t.output, out), isTrue,
            reason: '${lv.id} input=${t.input}');
      }
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}

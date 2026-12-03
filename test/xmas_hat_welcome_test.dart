import 'dart:math' as math;

import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/level_screen.dart';
import 'package:codecats/ui/santa_hat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.ensureLoaded();
  });

  test('Santa hat only in the Christmas season and not on xmas clips', () {
    expect(wearsSantaHat('nyan', DateTime(2026, 12, 2)), isTrue);
    expect(wearsSantaHat('nyan', DateTime(2027, 1, 6)), isTrue);
    expect(wearsSantaHat('nyan', DateTime(2027, 1, 7)), isFalse);
    expect(wearsSantaHat('nyan', DateTime(2026, 11, 30)), isFalse);
    expect(wearsSantaHat('xmas_gift', DateTime(2026, 12, 2)), isFalse);
  });

  testWidgets('overlay paints the hat over the child', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Center(
            child: SizedBox(
                width: 200,
                height: 200,
                child: SantaHatOverlay(
                    catId: 'nyan', child: ColoredBox(color: Colors.blue))))));
    expect(find.byKey(const ValueKey('santa_hat')),
        isChristmasSeason() ? findsOneWidget : findsNothing);
  });

  test('welcome cat is a random cat already won', () {
    final p = Progress.instance;
    p.unlockedCats.clear();
    expect(welcomeCat(p)?.id, 'vibing');
    p.unlockedCats.addAll(['nyan', 'oiia', 'banana']);
    final seen = {
      for (var i = 0; i < 60; i++) welcomeCat(p, math.Random(i))!.id,
    };
    expect(seen, {'nyan', 'oiia', 'banana'});
  });

  testWidgets('overlay supports intrinsic sizing', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Center(
            child: IntrinsicWidth(
                child: SantaHatOverlay(
                    catId: 'nyan',
                    child: SizedBox(
                        width: 120,
                        height: 120,
                        child: ColoredBox(color: Colors.blue)))))));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(SantaHatOverlay)), const Size(120, 120));
  });
}

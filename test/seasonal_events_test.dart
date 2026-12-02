import 'package:codecats/data/badges.dart';
import 'package:codecats/data/cats.dart';
import 'package:codecats/data/challenges.dart';
import 'package:codecats/data/christmas.dart';
import 'package:codecats/data/complexity.dart';
import 'package:codecats/data/ref_solutions.dart';
import 'package:codecats/data/worlds.dart';
import 'package:codecats/engine/complexity.dart';
import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/christmas_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.ensureLoaded();
  });
  setUp(() => Progress.instance.reset());
  test('the intended Christmas solutions satisfy the displayed star challenge',
      () {
    for (final level in kChristmasLevels) {
      final estimate = Complexity.analyze(refSolution(level.id)!).notation;
      expect(complexityOf(level).notation, estimate, reason: level.id);
      expect(
          challengeMet(level, fights: 1, codeRank: bigORank(estimate)), isTrue,
          reason: level.id);
    }
    expect(
        challengeMet(kChristmasLevels.last,
            fights: 1, codeRank: bigORank('O(n²)')),
        isFalse);
  });
  testWidgets('the workshop opens sequentially and only shows earned keepsakes',
      (tester) async {
    final p = Progress.instance;
    await tester.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> open() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MaterialApp(home: ChristmasScreen()));
    }

    await open();
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(4));
    expect(find.byType(ExpansionTile), findsNothing);
    p.levels['hw1'] = LevelProgress(solved: true, stars: 2);
    p.levels['hw2'] = LevelProgress(attempts: 3);
    p.levels['xmas1'] = LevelProgress(solved: true, stars: 3);
    await open();
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(3));
    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    expect(find.text('★★'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(ExpansionTile), matching: find.byType(ListTile)),
        findsNWidgets(2));
  });
  test(
      'Christmas lights award a medal once, independent of archived wins and campaign',
      () async {
    final p = Progress.instance;
    final oldCat = kCats.firstWhere((c) => c.trigger == CatTrigger.halloweenN);
    p.unlockedCats.add(oldCat.id);
    p.catOrigin[oldCat.id] = 'hw1|3';
    p.levels['hw1'] =
        LevelProgress(solved: true, stars: 3, failDay: 1, reviewStage: 1);
    expect(levelById('hw1'), isNotNull);
    expect(p.collectionCats.where((c) => c.trigger == CatTrigger.halloweenN),
        [oldCat]);
    expect(p.dueReviews, isNot(contains('hw1')));
    expect(p.bonusLevelId, isNull);
    for (final (i, lv) in kChristmasLevels.indexed) {
      expect(levelById(lv.id), lv);
      expect(nextLevel(lv.id), i < 4 ? kChristmasLevels[i + 1] : isNull);
      expect(checkGoalBadges(p).map((b) => b.id),
          isNot(contains('xmas_workshop')));
      p.levels[lv.id] = LevelProgress(solved: true, stars: 3);
      expect(orderedIds, isNot(contains(lv.id)));
    }
    expect(checkGoalBadges(p).map((b) => b.id), contains('xmas_workshop'));
    expect(checkGoalBadges(p), isEmpty);
    expect(p.solvedCount, 0);
    expect(p.totalStars, 0);
    expect(p.levels['hw1']!.stars, 3);
    expect(p.catOrigin[oldCat.id], 'hw1|3');
  });
}

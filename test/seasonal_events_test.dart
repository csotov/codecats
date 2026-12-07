import 'package:codecats/data/badges.dart';
import 'package:codecats/data/cats.dart';
import 'package:codecats/data/challenges.dart';
import 'package:codecats/data/christmas.dart';
import 'package:codecats/data/complexity.dart';
import 'package:codecats/data/ref_solutions.dart';
import 'package:codecats/data/worlds.dart';
import 'package:codecats/engine/complexity.dart';
import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/christmas_scene.dart';
import 'package:codecats/ui/christmas_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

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
        challengeMet(kChristmasLevels[kNorthStarLength - 1],
            fights: 1, codeRank: bigORank('O(n²)')),
        isFalse);
  });
  testWidgets('the workshop opens sequentially and only shows earned keepsakes',
      (tester) async {
    final p = Progress.instance;
    await tester.binding.setSurfaceSize(const Size(340, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> open() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(MaterialApp(
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!),
          home: const ChristmasScreen()));
    }

    await open();
    Finder tile(int n) =>
        find.widgetWithText(ListTile, '$n. ${kChristmasLevels[n - 1].titleEs}');
    expect(tester.widget<ListTile>(tile(1)).enabled, isTrue);
    expect(tester.widget<ChristmasScene>(find.byType(ChristmasScene)).finale,
        isFalse);
    expect(find.byType(VideoPlayer), findsNothing);
    await tester.scrollUntilVisible(tile(2), 180);
    expect(tester.widget<ListTile>(tile(2)).enabled, isFalse);
    await tester.scrollUntilVisible(
        find.textContaining('El Guardián de la Escarcha'), 350);
    expect(find.byType(ExpansionTile), findsNothing);
    p.levels['hw1'] = LevelProgress(solved: true, stars: 2);
    p.levels['hw2'] = LevelProgress(attempts: 3);
    p.levels['xmas1'] = LevelProgress(solved: true, stars: 3);
    await open();
    await tester.scrollUntilVisible(tile(2), 180);
    expect(tester.widget<ListTile>(tile(2)).enabled, isTrue);
    await tester.scrollUntilVisible(find.byType(ExpansionTile), 350);
    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    expect(find.text('★★'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(ExpansionTile), matching: find.byType(ListTile)),
        findsNWidgets(2));
    for (final lv in kChristmasLevels) {
      p.levels[lv.id] = LevelProgress(solved: true);
    }
    await open();
    expect(tester.widget<ChristmasScene>(find.byType(ChristmasScene)).finale,
        isTrue);
    expect(find.text('15 de 15 luces encendidas'), findsOneWidget);
    expect(find.byType(VideoPlayer), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('mounted workshop lights update immediately after a win',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!),
      home: const ChristmasScreen(),
    ));
    expect(find.text('0 de 15 luces encendidas'), findsOneWidget);
    Progress.instance.recordSolve('xmas1', 10, 3);
    await tester.pump();
    expect(find.text('1 de 15 luces encendidas'), findsOneWidget);
    expect(find.byIcon(Icons.lightbulb), findsOneWidget);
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
      expect(nextLevel(lv.id),
          i + 1 < kChristmasLevels.length ? kChristmasLevels[i + 1] : isNull);
      expect(lv.boss, i == 4 || i == 9);
      final northStar = checkGoalBadges(p).map((b) => b.id);
      expect(northStar.contains('xmas_northstar'), i == kNorthStarLength);
      p.levels[lv.id] = LevelProgress(solved: true, stars: 3);
      if (i < kWorkshopLength) {
        expect(checkGoalBadges(p).map((b) => b.id).contains('xmas_workshop'),
            i == kWorkshopLength - 1);
      }
      expect(orderedIds, isNot(contains(lv.id)));
    }
    expect(kChristmasLevels, hasLength(15));
    expect(p.badges, contains('xmas_northstar'));
    expect(p.badges, contains('xmas_workshop'));
    expect(checkGoalBadges(p), isEmpty);
    expect(p.solvedCount, 0);
    expect(p.totalStars, 0);
    expect(p.levels['hw1']!.stars, 3);
    expect(p.catOrigin[oldCat.id], 'hw1|3');
  });
}

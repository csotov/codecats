import 'package:codecats/data/cats.dart';
import 'package:codecats/services/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

extension on Progress {
  int awardHat(String id, {bool notebook = false}) {
    final h = awardWinHats(id,
        firstBattle: true, stars: 3, notebook: notebook, quizCorrect: null);
    return h.regular + h.notebook;
  }
}

void main() {
  test('quiz replay pays 3 or 5 according to this answer, never twice',
      () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    final before = p.coins;
    const boss = 'w1l10';
    p.of(boss).stars = 3;
    ({int regular, int notebook}) win(bool? quiz,
            {int stars = 2, bool first = true, bool notebook = true}) =>
        p.awardWinHats(boss,
            firstBattle: first,
            stars: stars,
            notebook: notebook,
            quizCorrect: quiz);
    expect(win(false, notebook: false).notebook, 0);
    expect(win(false, first: false).notebook, 0);
    expect(win(null).notebook, 0);
    expect(win(false), (regular: 0, notebook: 3));
    expect(p.claimNotebookTopUp(), 0);
    final partial = p.toSnapshot();
    expect(win(false).notebook, 0);
    expect(p.notebookPrizes, 1);
    expect(win(true).notebook, 2);
    expect(win(true, stars: 3), (regular: 1, notebook: 0));
    final full = p.toSnapshot();
    p.mergeSnapshotForTest(partial);
    expect(p.hats, 6);
    expect(p.coins, before + 6 * Progress.kHatCoins);
    await p.reset();
    p.mergeSnapshotForTest(partial);
    p.mergeSnapshotForTest(full);
    expect(p.hats, 6);
    expect(p.claimNotebookTopUp(), 0);
    expect(win(false).notebook, 0);
    await p.reset();
    expect(win(true), (regular: 0, notebook: 5));
    expect(win(false).notebook, 0);
    expect(p.hats, 5);
  });
  test('each later notebook review pays caps again, once', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    const id = 'w1l1';
    int win({bool? quiz = true}) {
      p.recordSolve(id, 10, 3, notebook: true);
      return p
          .awardWinHats(id,
              firstBattle: true, stars: 3, notebook: true, quizCorrect: quiz)
          .notebook;
    }

    p.recordSolve(id, 10, 3);
    p.awardWinHats(id,
        firstBattle: true, stars: 3, notebook: false, quizCorrect: null);
    p.recordFail(id);
    expect(win(), 5);
    // Not due yet: sending it again pays nothing.
    expect(win(), 0);
    p.of(id).reviewDue = 0;
    expect(win(quiz: false), 3);
    expect(win(), 0);
    p.of(id).reviewDue = 0;
    expect(win(), 5);
    expect(p.hats, 1 + 5 + 3 + 5);
    final snap = p.toSnapshot();
    // A fresh fail won the same day is not a spaced review.
    p.recordFail(id);
    expect(win(), 0);
    await p.reset();
    p.mergeSnapshotForTest(snap);
    expect(p.hats, 14);
  });
  test('coin cats arrive without a draw once the purse is big enough',
      () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.earnCoins(350);
    final got = pr.checkCoinCats().map((c) => c.id).toSet();
    final want = {
      for (final c in kCats)
        if (c.trigger == CatTrigger.coinsN && c.need <= 350) c.id
    };
    expect(got, want);
    expect(pr.checkCoinCats(), isEmpty);
  });

  test('gorrito gatuno is paid once per level', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    final before = pr.coins;
    expect(pr.awardHat('w1l1'), 1);
    expect(pr.awardHat('w1l1'), 0);
    expect(pr.hats, 1);
    expect(pr.coins, before + Progress.kHatCoins);
  });

  test('notebook pays five extra caps with or without the normal level cap',
      () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    final before = pr.coins;
    expect(pr.awardHat('w1l1', notebook: true), 6);
    expect(pr.awardHat('w1l1', notebook: true), 0);
    expect(pr.awardHat('w1l1'), 0);
    expect(pr.hats, 6);
    expect(pr.coins, before + 6 * Progress.kHatCoins);
    expect(pr.awardHat('w1l2'), 1);
    expect(pr.awardHat('w1l2', notebook: true), 5);
    expect(pr.hats, 12);
    expect(pr.notebookPrizes, 2);
    expect(pr.claimNotebookTopUp(), 0);
  });

  test('old notebook receipts receive only the missing four, once', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    final old = {
      'lv': {
        'w1l1': {'sm': 8 | 16},
        'w1l2': {'sm': 8 | 16},
        'w1l3': {'sm': 8}
      }
    };
    pr.mergeSnapshotForTest(old);
    final before = pr.coins;
    expect(pr.hats, 5);
    expect(pr.claimNotebookTopUp(), 8);
    expect(pr.hats, 13);
    expect(pr.coins, before + 8 * Progress.kHatCoins);
    pr.mergeSnapshotForTest(old);
    expect(pr.claimNotebookTopUp(), 0);
    expect(pr.awardHat('w1l1', notebook: true), 0);
    expect(pr.hats, 13);
    expect(pr.coins, before + 8 * Progress.kHatCoins);
  });

  test('merging a notebook top-up with a larger purse preserves its coins',
      () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    final old = {
      'lv': {
        'w1l1': {'sm': 24}
      },
      'mc': 100
    };
    p.mergeSnapshotForTest(old);
    expect(p.claimNotebookTopUp(), 4);
    final paid = p.toSnapshot();
    final rich = {...old, 'mc': 500};
    p.mergeSnapshotForTest(rich);
    expect(p.coins, 520);
    await p.reset();
    p.mergeSnapshotForTest(rich);
    p.mergeSnapshotForTest(paid);
    p.mergeSnapshotForTest(paid);
    expect(p.coins, 520);
    expect(p.claimNotebookTopUp(), 0);
  });

  test('a fresh device does not re-credit spent notebook coins', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    final spent = p.coins + 1;
    final snapshot = {
      'mc': spent,
      'lv': {
        'w1l1': {'sm': 8 | 16 | 32}
      },
    };
    p.mergeSnapshotForTest(snapshot);
    expect(p.coins, spent);
    expect(p.claimNotebookTopUp(), 0);
  });

  test(
      'merging current three and five cap receipts does not refund spent coins',
      () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    final partial = {
      'mc': 100,
      'lv': {
        'x': {'sm': 64}
      }
    };
    final spent = {
      'mc': 100,
      'lv': {
        'x': {'sm': 16 | 32 | 64}
      }
    };
    for (final snapshots in [
      [partial, spent],
      [spent, partial]
    ]) {
      await p.reset();
      for (final snapshot in snapshots) {
        p.mergeSnapshotForTest(snapshot);
      }
      expect(p.coins, 100);
      expect(p.hats, 5);
    }
  });

  test('5 caps trade for one of the next tier', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    for (var i = 1; i <= 6; i++) {
      pr.awardHat('w1l$i');
    }
    expect(pr.tradeHats(1), isFalse);
    expect(pr.tradeHats(0), isTrue);
    expect(pr.hatsInHand(0), 1);
    expect(pr.hatsInHand(1), 1);
    expect(pr.tradeHats(0), isFalse);
  });

  test('higher caps need only 2 of the tier below', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    for (var i = 1; i <= 320; i++) {
      pr.awardHat('x$i');
    }
    for (var i = 0; i < 64; i++) {
      expect(pr.tradeHats(0), isTrue);
    }
    expect(pr.tradeHats(0), isFalse);
    for (final (tier, n) in [
      (1, 32),
      (2, 16),
      (3, 8),
      (4, 4),
      (5, 2),
      (6, 1)
    ]) {
      for (var i = 0; i < n; i++) {
        expect(pr.tradeHats(tier), isTrue);
      }
      expect(pr.tradeHats(tier), isFalse);
    }
    expect(pr.hatsInHand(7), 1);
    expect(pr.tradeHats(7), isFalse);
    expect(pr.hatsInHand(0), 0);
  });

  test('the next 2 new levels pay 10 gift caps each, once', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    expect(pr.claimNewLevelGift(), isTrue);
    expect(pr.hats, 10);
    expect(pr.claimNewLevelGift(), isTrue);
    expect(pr.hats, 20);
    expect(pr.claimNewLevelGift(), isFalse);
    expect(pr.hats, 20);
  });

  test('fresh profiles have no unshown hats', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    expect(p.takeUnshownHats(), 0);
    expect(p.hatsShown, p.hats - p.notebookRepeatHats);
  });

  test('old profiles only owe notebook repeat hats', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    p.notebookRepeatHats = 10;
    expect(p.takeUnshownHats(), 10);
    expect(p.takeUnshownHats(), 0);
  });

  test('new hats after a celebration are unshown once', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    p.markHatsShown(0);
    p.earlyHats += 5;
    expect(p.takeUnshownHats(), 5);
    expect(p.takeUnshownHats(), 0);
  });

  test('a celebration only marks its hats, leaving old pending caps', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    p.notebookRepeatHats = 10;
    p.markHatsShown(0);
    p.earlyHats += 5;
    p.markHatsShown(5);
    expect(p.takeUnshownHats(), 10);
  });

  test('cloud hats newer than the watermark are unshown', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    p.hatsShown = p.hats;
    p.mergeSnapshotForTest({'hsn': p.hatsShown, 'eh': p.earlyHats + 5});
    expect(p.takeUnshownHats(), 5);
  });

  test('legacy cloud caps do not replay the full hat history', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    p.mergeSnapshotForTest({'eh': 20});
    expect(p.takeUnshownHats(), 0);
  });

  test('hat shown watermark merges monotonically', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    await p.reset();
    p.hatsShown = 3;
    p.mergeSnapshotForTest({'hsn': 8});
    expect(p.hatsShown, 8);
    expect(p.toSnapshot()['hsn'], 8);
    p.mergeSnapshotForTest({'eh': 2});
    expect(p.hatsShown, 8);
  });

  test('top hat gives the giant prize', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    final before = pr.coins;
    final cats = pr.claimHatPrize();
    expect(pr.coins, before + Progress.kHatPrizeCoins);
    expect(cats.length, Progress.kHatPrizeCats);
    expect(cats.every((c) => pr.unlockedCats.contains(c.id)), isTrue);
  });
}

import 'package:codecats/data/profe_talks.dart';
import 'package:codecats/services/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('error notebook: a fail is due now, a win schedules a 3-day review',
      () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    expect(pr.dueReviews, isEmpty);
    pr.recordFail('w1l2');
    expect(pr.dueReviews, ['w1l2']);
    expect(pr.of('w1l2').reviewStage, 0);
    pr.recordSolve('w1l2', 100, 3);
    expect(pr.of('w1l2').reviewStage, 1);
    expect(pr.dueReviews, isEmpty);
    expect(pr.upcomingReviews, ['w1l2']);
    expect(pr.daysUntilReview('w1l2'), 3);
    // Re-solving before the due date does not advance the ladder.
    pr.recordSolve('w1l2', 100, 3);
    expect(pr.of('w1l2').reviewStage, 1);
    // Levels won without ever failing never enter the notebook.
    pr.recordSolve('w1l1', 100, 3);
    expect(pr.upcomingReviews, ['w1l2']);
    expect(pr.dayStats(DateTime.now()), [3, 1, 0, 0]);
  });

  test('golden bonus: only levels beaten once, due today, one per day',
      () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.recordFail('w1l3');
    expect(pr.bonusLevelId, isNull); // fresh fails are not bonus material
    expect(pr.unsolvedFails, ['w1l3']);
    pr.recordSolve('w1l3', 100, 3);
    expect(pr.bonusLevelId, isNull); // review is 3 days away
    pr.of('w1l3').reviewDue -= 3; // pretend 3 days passed
    expect(pr.bonusLevelId, 'w1l3');
    final card = pr.awardGoldenCard(['a', 'b']);
    expect(['a', 'b'], contains(card));
    expect(pr.goldenCards, {card});
    expect(pr.bonusLevelId, isNull); // one bonus per day
    expect(pr.trophyPieces, 1);
    expect(pr.trophies, 0);
    final snap = pr.toSnapshot();
    expect(snap['gc'], [card]);
    expect(snap['bd'], greaterThan(0));
  });

  test('notebook fields and day stats survive save/load and cloud merge',
      () async {
    final lp = LevelProgress(failDay: 20000, reviewStage: 2, reviewDue: 20010);
    final back = LevelProgress.fromJson(lp.toJson());
    expect(back.failDay, 20000);
    expect(back.reviewStage, 2);
    expect(back.reviewDue, 20010);
    expect(LevelProgress.fromJson(LevelProgress().toJson()).failDay, 0);

    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.recordQuiz('n', true);
    pr.recordQuiz('n', false);
    pr.recordQuiz('n', false);
    expect(pr.quiz['n'], [1, 2]);
    final snap = pr.toSnapshot();
    expect(snap['qz'], {
      'n': [1, 2]
    });
    expect(snap.containsKey('dy'), isTrue);
    expect(snap.containsKey('rot'), isTrue);
  });

  test('professor rotation cycles through every variant before repeating',
      () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    final seen = [for (var i = 0; i < 4; i++) pr.nextRot('bo_n', 4)];
    expect(seen, [0, 1, 2, 3]);
    expect(pr.nextRot('bo_n', 4), 0);
    expect(pr.nextRot('other', 3), 0);
  });

  test('talk bank has es/en pairs and quizzes point at a valid option', () {
    for (final talks in kMentalTalks.values) {
      expect(talks, isNotEmpty);
      for (final t in talks) {
        expect(t.length, 2);
        expect(t[0].split('\n').length, t[1].split('\n').length);
      }
    }
    for (final qs in kBigOQuiz.values) {
      for (final q in qs) {
        expect(q.answer, inInclusiveRange(0, q.optsEs.length - 1));
        expect(q.optsEs.length, q.optsEn.length);
      }
    }
    for (final vs in kBigOVariants.values) {
      expect(vs.length, greaterThanOrEqualTo(2));
      for (final v in vs) {
        expect(v.es.length, v.en.length);
      }
    }
  });

  test('a level won with the code hint comes back tomorrow, then in 3 days',
      () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.coins = 1000;
    for (var i = 0; i < Progress.kRedoHint - 1; i++) {
      pr.buyHint('w2l3');
    }
    pr.recordSolve('w2l3', 100, 3);
    expect(pr.lastRedoScheduled, isFalse);
    expect(pr.upcomingReviews, isEmpty);
    pr.buyHint('w2l4');
    pr.buyHint('w2l4');
    pr.buyHint('w2l4');
    pr.buyHint('w2l4');
    pr.recordSolve('w2l4', 100, 3);
    expect(pr.lastRedoScheduled, isTrue);
    expect(pr.upcomingReviews, ['w2l4']);
    expect(pr.daysUntilReview('w2l4'), 1);
    // Replaying today neither reschedules nor advances it.
    pr.recordSolve('w2l4', 100, 3);
    expect(pr.lastRedoScheduled, isFalse);
    expect(pr.of('w2l4').reviewStage, 1);
    // The redo (due tomorrow) leads to one more in 3 days, then done.
    final lp = pr.of('w2l4');
    lp.reviewDue = lp.reviewDue - 1;
    expect(pr.redoPending('w2l4'), isTrue);
    // Replaying from the map (all hints available) does not count.
    pr.recordSolve('w2l4', 100, 3);
    expect(lp.reviewStage, 1);
    pr.recordSolve('w2l4', 100, 3, notebook: true);
    expect(lp.reviewStage, 2);
    expect(pr.daysUntilReview('w2l4'), 3);
  });

  test('old copied levels are scheduled three per day', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    for (var i = 1; i <= 4; i++) {
      final p = pr.of('w3l$i');
      p.solved = true;
      p.hintsBought = 5;
    }
    pr.of('w3l9')
      ..solved = true
      ..hintsBought = 2;
    expect(pr.scheduleOldRedos(), 4);
    expect(pr.scheduleOldRedos(), 0);
    final days = [for (var i = 1; i <= 4; i++) pr.daysUntilReview('w3l$i')]
      ..sort();
    expect(days, [1, 1, 1, 2]);
    expect(pr.upcomingReviews, isNot(contains('w3l9')));
  });

  test('syncing an old finished ladder keeps a fresh redo', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    final lp = pr.of('w3l5')
      ..solved = true
      ..hintsBought = 5
      ..failDay = 10
      ..reviewStage = 3
      ..reviewDue = 20;
    expect(pr.scheduleOldRedos(), 1);
    final due = lp.reviewDue;
    pr.mergeSnapshotForTest({
      'lv': {
        'w3l5': {'s': true, 'st': 3, 'hb': 5, 'fd': 10, 'rs': 3, 'rv': 20},
      },
    });
    expect(lp.reviewStage, 1);
    expect(lp.reviewDue, due);
    expect(pr.redoPending('w3l5'), isTrue);
  });

  test('failing a level already in its reviews makes it due today', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.recordFail('w1l1');
    pr.recordSolve('w1l1', 100, 3);
    expect(pr.upcomingReviews, ['w1l1']);
    pr.recordFail('w1l1');
    expect(pr.dueReviews, ['w1l1']);
    expect(pr.of('w1l1').reviewStage, 0);
    pr.of('w1l1')
      ..reviewStage = 3
      ..reviewDue = 0;
    pr.recordFail('w1l1');
    expect(pr.dueReviews, ['w1l1']);
  });

  test('a newer fail survives syncing an older review ladder', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.recordSolve('w1l1', 100, 3);
    pr.of('w1l1')
      ..failDay = 10
      ..reviewStage = 2
      ..reviewDue = 99999;
    pr.recordFail('w1l1');
    pr.mergeSnapshotForTest({
      'lv': {
        'w1l1': {'s': true, 'st': 3, 'fd': 10, 'rs': 2, 'rv': 99999},
      },
    });
    expect(pr.of('w1l1').reviewStage, 0);
    expect(pr.dueReviews, ['w1l1']);
  });

  test('a fail on a review due today keeps it as the Bonus', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.recordSolve('w1l1', 100, 3);
    pr.of('w1l1')
      ..failDay = 10
      ..reviewStage = 1
      ..reviewDue = 11;
    pr.recordFail('w1l1');
    expect(pr.of('w1l1').reviewStage, 1);
    expect(pr.bonusLevelId, 'w1l1');
  });

  test('a second fail the same day survives syncing the earlier win', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.recordFail('w1l1');
    pr.recordSolve('w1l1', 100, 3);
    final synced = pr.of('w1l1').toJson();
    await Future<void>.delayed(const Duration(milliseconds: 2));
    pr.recordFail('w1l1');
    pr.mergeSnapshotForTest({
      'lv': {'w1l1': synced},
    });
    expect(pr.of('w1l1').reviewStage, 0);
    expect(pr.dueReviews, ['w1l1']);
  });

  test('a map win clears a fresh fail on a rewritten level', () async {
    SharedPreferences.setMockInitialValues({});
    final pr = Progress.instance;
    await pr.ensureLoaded();
    await pr.reset();
    pr.recordSolve('w1l1', 100, 3);
    pr.of('w1l1')
      ..starMask |= Progress.kRedoBit
      ..failDay = 10
      ..reviewStage = 3;
    pr.recordFail('w1l1');
    pr.recordSolve('w1l1', 100, 3);
    expect(pr.of('w1l1').reviewStage, 1);
    expect(pr.unsolvedFails, isEmpty);
  });
}

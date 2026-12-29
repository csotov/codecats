import 'package:codecats/services/progress.dart';
import 'package:codecats/data/badges.dart';
import 'package:codecats/ui/departamental_talk.dart';
import 'package:codecats/ui/map_screen.dart';
import 'package:codecats/ui/meme_player.dart';
import 'package:codecats/ui/victory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final p = Progress.instance;
  List<String> pending() => p.pendingCatNotices.map((c) => c.id).toList();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await p.ensureLoaded();
  });
  setUp(() => p.reset());

  test('legacy snapshots recover recent awards without flooding old profiles',
      () async {
    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);
    final legacy = {
      'cats': ['floppa', 'rich', 'happy', 'banana'],
      'co': {
        'floppa': 'w5l1|3|$yesterday',
        'rich': 'w5l1|3|$yesterday',
        'happy': '|0|2025-01-01'
      }
    };
    p.mergeSnapshotForTest(legacy);
    expect(pending(), unorderedEquals(['floppa', 'rich']));
    p.acknowledgeCat('floppa');
    final original = p.active!.id;
    await Future<void>.delayed(Duration.zero);
    await p.createProfile('Otro', '🐈');
    expect(pending(), isEmpty);
    await p.switchProfile(original);
    p.mergeSnapshotForTest(legacy);
    expect(pending(), ['rich']);
    p.mergeSnapshotForTest({
      'cats': ['rich'],
      'catReceipts': ['rich']
    });
    expect(pending(), isEmpty);
    expect(p.unlockedCats, containsAll(legacy['cats'] as List));
  });

  testWidgets('Back on the map defers notices until the player asks for them',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(340, 620);
    addTearDown(tester.view.reset);
    p.markTalkSeen(DepartamentalTalk.id);
    p.markSeen('rich');
    p.awardBadges(kGoalBadges.map((b) => b.id));
    await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
        home: const MapScreen()));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }

    await tester.pump(const Duration(seconds: 2));
    await settle();
    await tester.tap(find.text('Ahora no'));
    await settle();
    await tester.pump(const Duration(seconds: 2));
    await settle();
    expect(find.text('Gato Millonario'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle();
    await tester.pump(const Duration(seconds: 6));
    await settle();
    expect(find.text('Gato Millonario'), findsNothing);
    expect(p.needsCatNotice('rich'), isTrue);
    await tester.tap(find.text('Ver gatos pendientes'));
    await settle();
    expect(find.text('Gato Millonario'), findsOneWidget);
    await tester.tap(find.text('¡Entendido!'));
    await settle();
    expect(p.needsCatNotice('rich'), isFalse);
    expect(find.text('Ver gatos pendientes'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Next level is still available after backing out of a notice',
      (tester) async {
    p.markSeen('floppa');
    p.markSeen('rich');
    var advanced = 0;
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (ctx) => Scaffold(
                    body: TextButton(
                  child: const Text('Victoria'),
                  onPressed: () => VictoryOverlay.show(ctx,
                      stars: 1,
                      xpEarned: 5,
                      hasNext: true,
                      onNext: () => advanced++),
                )))));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }

    await tester.tap(find.text('Victoria'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Siguiente nivel'));
    await settle();
    await tester.tap(find.text('Siguiente gato'));
    await settle();
    await tester.binding.handlePopRoute();
    await settle();
    expect(advanced, 0);
    expect(pending(), ['rich']);
    await tester.tap(find.text('Siguiente nivel'));
    await settle();
    expect(find.text('Gato Millonario'), findsOneWidget);
    await tester.tap(find.text('¡Entendido!'));
    await settle();
    expect(advanced, 1);
    expect(pending(), isEmpty);
    expect(find.byType(VictoryOverlay), findsNothing);
  });

  testWidgets('two unlocks each need confirmation, even without video',
      (tester) async {
    p.markSeen('floppa');
    p.markSeen('rich');
    bool? completed;
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (ctx) => Scaffold(
                body: TextButton(
                    onPressed: () async =>
                        completed = await showCatNotices(ctx),
                    child: const Text('Avisos'))))));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }

    await tester.tap(find.text('Avisos'));
    await settle();
    expect(find.text('Big Floppa'), findsOneWidget);
    await tester.tap(find.text('Siguiente gato'));
    await settle();
    expect(find.text('Gato Millonario'), findsOneWidget);
    expect(pending(), ['rich']);
    await tester.binding.handlePopRoute();
    await settle();
    expect(completed, isFalse);
    expect(pending(), ['rich']);
    await tester.tap(find.text('Avisos'));
    await settle();
    await tester.tap(find.text('¡Entendido!'));
    await settle();
    expect(completed, isTrue);
    p.markSeen('rich');
    expect(pending(), isEmpty);
    expect(tester.takeException(), isNull);
  });
}

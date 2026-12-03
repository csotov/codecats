import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/christmas_hunt.dart';
import 'package:codecats/ui/map_screen.dart';
import 'package:codecats/ui/notebook_notice.dart';
import 'package:codecats/ui/review_screen.dart';
import 'package:codecats/ui/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final p = Progress.instance;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await p.ensureLoaded();
  });
  setUp(() => p.reset());

  testWidgets('the Christmas postcard opens the decorated map on a phone',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(340, 620);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: const SplashScreen(),
    ));
    expect(find.text('Navidad en CodeCats'), findsOneWidget);
    final practice = find.textContaining('practicá las veces que necesites');
    expect(practice, findsOneWidget);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        1);
    await tester.tap(find.text('Navidad en CodeCats'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(MapScreen), findsOneWidget);
    expect(find.text('Regalos y duendes escondidos · 0/6'), findsOneWidget);
    expect(find.text('¡Ganá hasta 5 gorritos extra!').hitTestable(),
        findsOneWidget);
    await tester.tap(find.text('Abrir el cuaderno →').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final notebook = find.byType(ReviewScreen);
    expect(find.descendant(of: notebook, matching: practice), findsOneWidget);
    expect(p.talkSeen(NotebookNotice.id), isTrue);
    expect(
        find.descendant(
            of: notebook, matching: find.textContaining('5 extra por nivel')),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a hidden ornament reveals a name, survives sync and counts once',
      (tester) async {
    for (final s
        in ChristmasFind.values.where((s) => s != ChristmasFind.hats)) {
      expect(p.findChristmas(s.name), isTrue);
    }
    final before = p.coins;
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
      body: HiddenChristmasFind(ChristmasFind.hats),
    )));
    await tester.tap(find.byTooltip('Investigar el adorno'));
    await tester.pumpAndSettle();
    expect(find.text('Bufanda de medianoche'), findsOneWidget);
    expect(find.text('Sorpresas del Polo: 6/6'), findsOneWidget);
    expect(find.textContaining('¡Encontraste todo el equipo del trineo!'),
        findsOneWidget);
    await tester.tap(find.text('Seguir explorando'));
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('¡Equipo del trineo completo!'), findsOneWidget);
    expect(p.huntPrizeClaimed, isTrue);
    await tester.tap(find.text('¡Me lo pongo! 😼'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final paid = p.coins;
    expect(find.byTooltip('Bufanda de medianoche'), findsOneWidget);
    expect(p.findChristmas(ChristmasFind.hats.name), isFalse);
    final saved = p.toSnapshot();
    final discoveries = Map<String, dynamic>.from(saved['mg'] as Map);
    await p.reset();
    expect(christmasFindCount(p), '0/6');
    p.mergeSnapshotForTest({'mg': discoveries});
    expect(christmasFindCount(p), '6/6');
    expect(paid,
        before + Progress.kHuntCoins + Progress.kHatCoins * Progress.kHuntHats);
    expect(p.huntPrizeClaimed, isTrue);
    expect(p.solvedCount, 0);
    expect(p.unlockedCats, isEmpty);
  });
}

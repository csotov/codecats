import 'package:codecats/ui/hat_celebration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (regular, notebook) in [
    (1, 0),
    (0, 3),
    (0, 2),
    (1, 2),
    (0, 5),
    (1, 5)
  ]) {
    testWidgets('level reward names $regular regular and $notebook extra caps',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (ctx) {
        return TextButton(
            onPressed: () => HatCelebration.showLevelReward(ctx,
                regular: regular, notebook: notebook, total: 14),
            child: const Text('Win'));
      })));
      await tester.tap(find.text('Win'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      expect(
          find.text('¡Ganaste $notebook gorritos por el cuaderno de errores!'),
          notebook > 0 ? findsOneWidget : findsNothing);
      expect(find.textContaining('+1 gorrito normal'),
          notebook > 0 && regular > 0 ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  for (var tier = 0; tier <= 7; tier++) {
    testWidgets('hat celebration tier $tier plays without errors',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: HatCelebrationView(
              coins: 5, total: 3, tier: tier, title: 'T', subtitle: 'S')));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(find.text('T'), findsOneWidget);
    });
  }

  testWidgets('cosmic hat prize drops a gold bag and counts the coins',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GoldBagView(coins: 1000)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('💰'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('+1000 Miaudólares'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gold bag button stays reachable in a short window',
      (tester) async {
    tester.view.physicalSize = const Size(640, 260);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: GoldBagView(coins: 1000)));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('¡A mi bolsillo!'));
    await tester.pump();
  });
}

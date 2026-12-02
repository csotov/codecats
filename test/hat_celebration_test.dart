import 'package:codecats/ui/hat_celebration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}

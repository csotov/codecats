import 'package:codecats/ui/victory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (hats, text) in [(0, '+0 🧢 gorritos'), (5, '+5 🧢 gorritos')]) {
    testWidgets('victory always shows the caps earned ($hats)', (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: VictoryOverlay(
              stars: 3,
              xpEarned: 5,
              hasNext: false,
              onNext: () {},
              hats: hats,
              hatsNote: 'Ya tenías el gorrito de este nivel.')));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text(text), findsOneWidget);
      expect(find.text('Ya tenías el gorrito de este nivel.'),
          hats == 0 ? findsOneWidget : findsNothing);
    });
  }
}

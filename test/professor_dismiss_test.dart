import 'package:codecats/ui/professor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping outside the bubble cancels the talk', (t) async {
    var closed = false;
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () => ProfessorDialog.show(c, ['uno', 'dos'])
              .then((_) => closed = true),
          child: const Text('abrir'),
        ),
      ),
    ));
    await t.tap(find.text('abrir'));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(ProfessorSays), findsOneWidget);

    // Inside the bubble: stays open.
    await t.tap(find.byType(ProfessorSays), warnIfMissed: false);
    await t.pump(const Duration(seconds: 1));
    expect(closed, isFalse);

    // Outside (bottom corner of the dim layer): closes.
    final s = t.getSize(find.byType(MaterialApp));
    await t.tapAt(Offset(s.width - 5, s.height - 5));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(closed, isTrue);
    expect(find.byType(ProfessorSays), findsNothing);
  });
}

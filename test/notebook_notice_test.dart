import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/map_screen.dart';
import 'package:codecats/ui/notebook_notice.dart';
import 'package:codecats/ui/review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'notebook news waits for a choice and is acknowledged per profile',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    final first = p.active!.id;
    final hats = p.hats;

    Future<void> enterMap() async {
      await tester.pumpWidget(MaterialApp(
          builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              ),
          home: const MapScreen()));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }

    final dialog = find.byType(AlertDialog);
    final title = find.descendant(
        of: dialog, matching: find.text('¡Ganá hasta 5 gorritos extra!'));
    await enterMap();
    expect(title, findsOneWidget);
    expect(p.talkSeen(NotebookNotice.id), isFalse);
    await tester.pump(const Duration(seconds: 8));
    expect(title, findsOneWidget);
    await tester.tap(find.text('Ahora no').hitTestable());
    await tester.pumpAndSettle();
    expect(p.talkSeen(NotebookNotice.id), isTrue);
    expect(p.hats, hats);
    expect(find.byType(MapScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await p.createProfile('Otro jugador', '🐯');
    await enterMap();
    expect(title, findsOneWidget);
    await tester.tap(find.text('Abrir el cuaderno').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(p.talkSeen(NotebookNotice.id), isTrue);

    await tester.pumpWidget(const SizedBox());
    await p.switchProfile(first);
    await enterMap();
    expect(title, findsNothing);
    expect(find.text('Abrir el cuaderno →').hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

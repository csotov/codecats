import 'package:codecats/data/badges.dart';
import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/badge_shop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.ensureLoaded();
  });
  setUp(() => Progress.instance.reset());

  test('bronze album has unique bronze medals', () {
    final ids = {
      ...kShopBadges.map((b) => b.id),
      ...kGoalBadges.map((b) => b.id),
      ...kBronzeBadges.map((b) => b.id)
    };
    expect(ids.length,
        kShopBadges.length + kGoalBadges.length + kBronzeBadges.length);
    for (final b in kBronzeBadges) {
      expect(b.id, startsWith('b_'));
      expect(b.earned, isNotNull);
      expect(badgeById(b.id), same(b));
    }
  });

  test('bronze opens only after every first-album goal', () {
    final p = Progress.instance;
    for (var i = 0; i < 25; i++) {
      p.of('fake$i').starMask |= 8;
    }
    expect(p.hats, greaterThanOrEqualTo(25));
    expect(bronzeOpen(p), isFalse);
    expect(checkGoalBadges(p).any((b) => b.id.startsWith('b_')), isFalse);
    p.awardBadges(kGoalBadges.map((b) => b.id));
    expect(bronzeOpen(p), isTrue);
    expect(checkGoalBadges(p).map((b) => b.id), contains('b_hats25'));
  });

  for (final open in [false, true]) {
    testWidgets('goals tab shows the bronze album (open: $open)', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 1300));
      final p = Progress.instance;
      p.awardBadges(
          kGoalBadges.take(open ? kGoalBadges.length : 25).map((b) => b.id));
      await t.pumpWidget(const MaterialApp(home: BadgeShopScreen()));
      await t.tap(find.textContaining(open ? '🥉 Logros' : 'Logros 2'));
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      if (open) {
        expect(find.textContaining('¡Logros de bronce!'), findsOneWidget);
        expect(find.byType(OldLevelsTip), findsOneWidget);
      } else {
        await t.scrollUntilVisible(find.textContaining('Te faltan 3'), 500,
            scrollable: find.byType(Scrollable).last);
        expect(find.textContaining('Te faltan 3'), findsOneWidget);
      }
      expect(t.takeException(), isNull);
    });
  }
}

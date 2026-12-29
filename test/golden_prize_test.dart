import 'package:codecats/services/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.ensureLoaded();
  });
  setUp(() => Progress.instance.reset());

  test('15 golden cards pay 30 caps exactly once', () {
    final p = Progress.instance;
    p.goldenCards.addAll([for (var i = 0; i < 14; i++) 'c$i']);
    expect(p.claimGoldenPrize(), isFalse);
    p.goldenCards.add('c14');
    final hats = p.hats, coins = p.coins;
    expect(p.claimGoldenPrize(), isTrue);
    expect(p.hats, hats + 30);
    expect(p.coins, coins + Progress.kHatCoins * 30);
    expect(p.claimGoldenPrize(), isFalse);
    expect(p.hats, hats + 30);
  });

  test('resetting progress takes the prize caps away', () async {
    final p = Progress.instance;
    p.goldenCards.addAll([for (var i = 0; i < 15; i++) 'c$i']);
    expect(p.claimGoldenPrize(), isTrue);
    await p.reset();
    expect(p.goldenPrizeClaimed, isFalse);
    expect(p.hats, 0);
  });
}

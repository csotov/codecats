import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/christmas_hunt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.ensureLoaded();
  });
  setUp(() => Progress.instance.reset());

  test('finding every gift and elf pays the prize exactly once', () {
    final p = Progress.instance;
    final spots = ChristmasFind.values.map((s) => s.name).toList();
    for (final s in spots.skip(1)) {
      p.findChristmas(s);
    }
    expect(p.claimHuntPrize(spots), isFalse);
    p.findChristmas(spots.first);
    final hats = p.hats, coins = p.coins;
    expect(p.claimHuntPrize(spots), isTrue);
    expect(p.hats, hats + Progress.kHuntHats);
    expect(p.coins,
        coins + Progress.kHuntCoins + Progress.kHatCoins * Progress.kHuntHats);
    expect(p.claimHuntPrize(spots), isFalse);
    expect(p.hats, hats + Progress.kHuntHats);
  });

  test('resetting progress lets the prize be won again', () async {
    final p = Progress.instance;
    final spots = ChristmasFind.values.map((s) => s.name).toList();
    spots.forEach(p.findChristmas);
    expect(p.claimHuntPrize(spots), isTrue);
    await p.reset();
    expect(p.huntPrizeClaimed, isFalse);
    expect(p.hats, 0);
    spots.forEach(p.findChristmas);
    expect(p.claimHuntPrize(spots), isTrue);
  });
}

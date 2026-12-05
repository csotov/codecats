import 'package:codecats/data/challenges.dart';
import 'package:codecats/data/ref_solutions.dart';
import 'package:codecats/data/worlds.dart';
import 'package:codecats/engine/complexity.dart';
import 'package:codecats/models.dart';
import 'package:flutter_test/flutter_test.dart';

Level _level(String id) =>
    kWorlds.expand((w) => w.levels).firstWhere((l) => l.id == id);

void main() {
  test('the reference solution earns every Big O challenge', () {
    for (final l in kWorlds.expand((w) => w.levels)) {
      final ref = refSolution(l.id);
      if (ref == null) continue;
      final rank = bigORank(Complexity.analyze(ref).notation);
      expect(challengeMet(l, fights: 1, codeRank: rank), isTrue, reason: l.id);
    }
  });

  test('drawing a triangle asks for O(n²), not O(n)', () {
    const code = '#include <iostream>\nusing namespace std;\nint main() {\n'
        'int n; cin >> n;\nfor (int i = 1; i <= n; i++) {\n'
        'for (int j = 1; j <= i; j++) { cout << "*"; }\ncout << "\\n";\n}\n}';
    final rank = bigORank(Complexity.analyze(code).notation);
    for (final id in ['w3l9', 'w3l25']) {
      final l = _level(id);
      expect(challengeText(l), contains('O(n²)'));
      expect(challengeMet(l, fights: 1, codeRank: rank), isTrue);
      expect(challengeMet(l, fights: 1, codeRank: 5), isFalse);
    }
  });
  test('trying every divisor up to n misses the √n challenge', () {
    const slow = 'bool p(int n){ if (n < 2) return false; '
        'for (int d = 2; d < n; d++) if (n % d == 0) return false; '
        'return true; }';
    const fast = 'bool p(int n){ if (n < 2) return false; '
        'for (int d = 2; (long long)d * d <= n; d++) '
        'if (n % d == 0) return false; return true; }';
    final l = _level('w5l8');
    int rank(String c) => bigORank(Complexity.analyze(c).notation);
    expect(Complexity.analyze(fast).notation, 'O(√n)');
    expect(challengeMet(l, fights: 1, codeRank: rank(fast)), isTrue);
    expect(challengeMet(l, fights: 1, codeRank: rank(slow)), isFalse);
  });

  test('n / d bounds count as √n, and √n misses a log n goal', () {
    const div = 'bool p(int n){ for (int d = 2; d <= n / d; d++) '
        'if (n % d == 0) return false; return true; }';
    expect(Complexity.analyze(div).notation, 'O(√n)');
    expect(bigORank('O(√n)'), greaterThan(bigORank('O(log n)')));
    expect(bigORank('O(√n)'), lessThan(bigORank('O(n)')));
  });

  test('a √n filter inside a loop to n is still O(n)', () {
    const code = 'int main(){ int n, c = 0; cin >> n; '
        'for (int d = 1; d <= n; d++) if (n % d == 0 && d <= n / d) c++; '
        'cout << c; }';
    expect(Complexity.analyze(code).notation, 'O(n)');
  });

  test('starting at √n and walking to n is still O(n)', () {
    const code = 'int main(){ int n, c = 0; cin >> n; '
        'for (int d{(int)sqrt(n)}; d <= n; d++) c++; cout << c; }';
    expect(Complexity.analyze(code).notation, 'O(n)');
  });

  test('a √n bound saved in a variable counts as √n', () {
    const code = 'bool p(int n){ for (int d = 2, lim = sqrt(n); d <= lim; d++) '
        'if (n % d == 0) return false; return true; }';
    expect(Complexity.analyze(code).notation, 'O(√n)');
  });

  test('a reassigned bound or a second loop to n is not √n', () {
    const reassigned = 'bool p(int n){ int lim = sqrt(n); lim = n / 2; '
        'for (int d = 2; d <= lim; d++) if (n % d == 0) return false; '
        'return true; }';
    const twoLoops = 'int main(){ int n, c = 0; cin >> n; '
        'for (int d = 1; d * d <= n; d++) if (n % d == 0) c++; '
        'for (int d = 1; d <= n; d++) if (n % d == 0) c++; cout << c; }';
    expect(Complexity.analyze(reassigned).notation, 'O(n)');
    expect(Complexity.analyze(twoLoops).notation, 'O(n)');
  });

  test('√n bounds declared in an else or after a fixed loop still count', () {
    const inElse = 'bool p(int n){ if (n < 2) return false; else '
        '{ int lim = sqrt(n); for (int d = 2; d <= lim; d++) '
        'if (n % d == 0) return false; } return true; }';
    const fixedFirst = 'bool p(int n){ for (int d = 2; d <= 3; d++) '
        'if (n % d == 0 && n != d) return false; '
        'for (int d = 5; d * d <= n; d++) if (n % d == 0) return false; '
        'return true; }';
    expect(Complexity.analyze(inElse).notation, 'O(√n)');
    expect(Complexity.analyze(fixedFirst).notation, 'O(√n)');
  });
}

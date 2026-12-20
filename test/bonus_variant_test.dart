import 'dart:math' as math;

import 'package:codecats/data/ref_solutions.dart';
import 'package:codecats/ui/bonus_variant.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mutation changes exactly one body line', () {
    const code = '#include <iostream>\nusing namespace std;\nint main() {\n'
        '    int a, b;\n    cin >> a >> b;\n    cout << a + b << endl;\n'
        '    return 0;\n}';
    final m = mutateCode(code, math.Random(3))!;
    final before = code.split('\n'), after = m.$2.split('\n');
    expect(after.length, before.length);
    var diff = 0;
    for (var i = 0; i < before.length; i++) {
      if (before[i] != after[i]) {
        diff++;
        expect(i, m.$1);
      }
    }
    expect(diff, 1);
    expect(mutateCode('int main() {\n    cout << "Hola";\n}', math.Random(1)),
        isNull);
  });

  test('reorder: long programs mix the body, short ones the whole file', () {
    const head = '#include <iostream>\nusing namespace std;\nint main() {\n';
    const tail = '    return 0;\n}';
    final short = '$head    int n;\n    cin >> n;\n$tail'.split('\n');
    expect(reorderLines(short).length, 7);
    final long = ('$head    int n;\n    cin >> n;\n    int s = 0;\n'
            '    for (int i = 0; i < n; i++) {\n        int x;\n'
            '        cin >> x;\n        s += x;\n    }\n    cout << s;\n$tail')
        .split('\n');
    final got = [for (final i in reorderLines(long)) long[i].trim()];
    expect(got.length, 9);
    expect(got.first, 'int n;');
    expect(got.last, 'cout << s;');
  });

  test('reorder window mixes at most 10 consecutive lines', () {
    expect(reorderWindow(6, math.Random(1)), (0, 6));
    for (var seed = 0; seed < 20; seed++) {
      final (a, b) = reorderWindow(17, math.Random(seed));
      expect(b - a, kReorderMax);
      expect(a >= 0 && b <= 17, isTrue);
    }
  });

  test('short winning code falls back to the longer reference solution', () {
    const short = 'int main() {\n    cout << 1;\n}';
    var longer = 0;
    for (final id in kRefSolutions.keys) {
      final ref = refSolution(id)!;
      final n = reorderLines(ref.split('\n')).length;
      final got = reorderCode(id, short);
      expect(got, n > 3 ? ref : short);
      if (n >= kReorderMin) longer++;
    }
    expect(longer, greaterThan(0));
  });
}

import 'package:codecats/services/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unsolved level resumes its draft', () {
    final lp = LevelProgress(code: 'int main() { // a medias');
    expect(lp.resumeCode().$1, 'int main() { // a medias');
  });

  test('solved level resumes the last winning program, not a later draft', () {
    final lp = LevelProgress(solved: true, code: 'borrador');
    expect(lp.resumeCode().$1, 'borrador');
    lp.addWin('int main() { return 0; }');
    lp.addWin('int main() { return 1; }');
    lp.code = 'otro borrador';
    expect(lp.resumeCode().$1, 'int main() { return 1; }');
  });

  test('skips programs written for the other judge format', () {
    bool grader(String c) => !c.contains('main(');
    final lp = LevelProgress(code: 'int main() {}');
    expect(lp.resumeCode(fits: grader).$1, '');
    lp.solved = true;
    lp.addWin('int main() { return 0; }');
    lp.code = 'int doble(int n) {';
    expect(lp.resumeCode(fits: grader).$1, 'int doble(int n) {');
    lp.addWin('int doble(int n) { return 2 * n; }');
    lp.addWin('int main() { return 0; }');
    expect(
        lp.resumeCode(fits: grader).$1, 'int doble(int n) { return 2 * n; }');
  });
}

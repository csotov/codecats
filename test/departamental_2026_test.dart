import 'dart:convert';
import 'dart:io';

import 'package:codecats/data/departamental_steps.dart';
import 'package:codecats/data/departamental_tasks.dart';
import 'package:codecats/engine/obi_judge.dart';
import 'package:codecats/engine/runner_remote.dart';
import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/departamental_practice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Run the actual single-source grader and batch driver locally instead of
// sending student programs to a network service during tests.
RemoteRunner localJudge(Directory dir) =>
    RemoteRunner(client: MockClient((req) async {
      final payload = jsonDecode(req.body);
      final file = File('${dir.path}/test.cpp')
        ..writeAsStringSync(payload['code']);
      final bin = '${dir.path}/judge';
      final cc =
          await Process.run('g++', ['-std=gnu++17', file.path, '-o', bin]);
      expect(cc.exitCode, 0, reason: cc.stderr.toString());
      final p = await Process.start(bin, []);
      final output = p.stdout.transform(utf8.decoder).join();
      p.stdin.write(payload['stdin']);
      await p.stdin.close();
      expect(await p.exitCode, 0);
      return http.Response(jsonEncode({'program_output': await output}), 200);
    }));

const solutions = {
  'teleferico': '''
std::vector<long long> travel;
long long period;
void inicializar(int, long long K, std::vector<long long> T) { travel=T; period=K; }
long long llegada(int a,int b,long long s) {
  for(int i=a;i<b;i++) s+=(period-s%period)%period+travel[i];
  return s;
}''',
  'cadenas': '''
long long eslabones(long long n) {
  long long best=IMPOSIBLE;
  for(long long k=2;k*k<=n;k++)
    if(n%k==0 && (n/k-k+1)%2==1) best=k;
  return best;
}''',
  'pixel': '''
#include <vector>
#include <string>
std::string pile;
int score=0;
std::vector<std::pair<std::string,int>> past;
void caer(char c) {
  past.emplace_back(pile,score);
  pile+=c;
  if(pile.size()>=3 && pile.substr(pile.size()-3)==std::string(3,c)) {
    pile.resize(pile.size()-3); score++;
  }
}
void deshacer() {
  if(!past.empty()) { pile=past.back().first; score=past.back().second; past.pop_back(); }
}
int puntaje() { return score; }''',
  'cmasmas': '''
long long elegir(long long n) {
  const __int128 scale = (__int128)10000000000LL * 10000000000LL;
  const __int128 log2base10 = (__int128)3010299956 * 10000000000LL + 6398119521LL;
  return n * log2base10 / scale;
}''',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('each official task has distinct score keys and three reading steps',
      () {
    final keys = <String>{};
    for (final t in kDepartamentalTasks) {
      expect(t.subtasks.fold(0, (s, st) => s + st.pts), 100);
      expect(kDepartamentalSteps[t.id], hasLength(3));
      for (var i = 0; i < t.subtasks.length; i++) {
        expect(keys.add(t.scoreKey(i)), isTrue);
        expect(t.subtasks[i].tests, isNotEmpty);
      }
    }
    expect(keys.length, 18);
  });

  for (final t in kDepartamentalTasks) {
    test('${t.file}: original examples and all practice groups on g++',
        () async {
      final dir = Directory.systemTemp.createTempSync('dep26');
      final judge = ObiJudge(t, runner: localJudge(dir));
      addTearDown(() {
        judge.dispose();
        dir.deleteSync(recursive: true);
      });
      final code = solutions[t.file]!;
      for (final ex in t.examples) {
        final result = await judge.runSample(code, ex.first);
        expect(result.output.trim(), ex.last);
      }
      final good = await judge.judgeAll(code);
      expect(good.where((r) => !r.ok).map((r) => r.error), isEmpty);
      expect((await judge.judgeSubtask(code, 0)).ok, isTrue);
      final starter = await judge.judgeAll(t.starter);
      expect(starter.any((r) => r.ok), isFalse);
      if (t.file == 'cadenas') {
        const onlySquares = '''
long long eslabones(long long n) {
  for(long long k=2;k*k<=n;k++) if(k*k==n) return k;
  return IMPOSIBLE;
}''';
        final partial = await judge.judgeAll(onlySquares);
        expect([
          for (var i = 0; i < partial.length; i++)
            if (partial[i].ok) t.subtasks[i].pts
        ], [
          21
        ]);
      }
    }, skip: Process.runSync('which', ['g++']).exitCode != 0);
  }

  testWidgets('reading feedback, retry and completion survive reopening',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress.instance;
    await p.ensureLoaded();
    final t = kDepartamentalTasks.first;
    final screen = MaterialApp(home: DepartamentalPractice(task: t));
    await tester.pumpWidget(screen);
    await tester.enterText(find.byType(TextField).first, '10');
    await tester.tap(find.text('Comprobar').first);
    await tester.pump();
    expect(find.text(kDepartamentalSteps[t.id]!.first.hint), findsOneWidget);
    expect(p.scores[stepScoreKey(t.id, 0)], isNull);
    await tester.enterText(find.byType(TextField).first, '15');
    await tester.tap(find.text('Comprobar').first);
    await tester.pump();
    expect(p.scores[stepScoreKey(t.id, 0)], 1);
    expect(p.scores[t.scoreKey(0)], isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(screen);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}

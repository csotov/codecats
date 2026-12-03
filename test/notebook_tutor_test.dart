import 'dart:convert';

import 'package:codecats/data/worlds.dart';
import 'package:codecats/ui/gemini_tutor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('notebook chat cannot inherit or unlock a campaign solution',
      (t) async {
    final requests = <Map<String, dynamic>>[];
    final client = MockClient((req) async {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      requests.add(body);
      return http.Response(
          jsonEncode(body['mode'] == 'notebook' && requests.length != 4
              ? {
                  'mode': 'notebook',
                  'concept': 'decide',
                  'text': 'Tarjeta segura'
                }
              : {'text': 'Respuesta normal'}),
          200);
    });
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (ctx) => Scaffold(
                  body: Row(children: [
                    for (final notebook in [false, true])
                      TextButton(
                          onPressed: () => openGeminiTutor(ctx,
                              level: levelById('w1l10')!,
                              notebook: notebook,
                              problem: 'Enunciado',
                              fails: () => 5,
                              code: () => notebook
                                  ? throw StateError('read notebook editor')
                                  : 'Código normal',
                              client: client),
                          child: Text(notebook ? 'Cuaderno' : 'Campaña')),
                  ]),
                ))));
    Future<void> ask(String question) async {
      await t.enterText(find.byType(TextField), question);
      await t.tap(find.byIcon(Icons.send));
      await t.pumpAndSettle();
    }

    await t.tap(find.text('Campaña'));
    await t.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await ask('Pregunta normal');
    }
    expect(requests.first['solution'], isNull);
    expect(requests.last['solution'], isNotNull);
    await t.tap(find.byIcon(Icons.close));
    await t.pumpAndSettle();
    await t.tap(find.text('Cuaderno'));
    await t.pumpAndSettle();
    expect(find.text('Respuesta normal'), findsNothing);
    for (var i = 0; i < 4; i++) {
      await ask('Otra pista');
      expect(requests.last.keys, unorderedEquals(['mode', 'messages']));
      expect(jsonEncode(requests.last), isNot(contains('Pregunta normal')));
      expect(find.text('Respuesta normal'), findsNothing);
    }
    expect(find.text('Tarjeta segura'), findsWidgets);
  });
}

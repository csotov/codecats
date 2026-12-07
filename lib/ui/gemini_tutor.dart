import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../data/ref_solutions.dart';
import '../models.dart';
import '../services/cloud.dart';
import '../services/progress.dart';

/// Lost battles and questions to Gemini before it may show the solution.
const kTutorFailsForSolution = 3;
const kTutorAsksForSolution = 3;

final _chats = <String, List<({bool me, String text})>>{};

/// Gemini as a tutor in a side panel (half the screen on wide layouts).
Future<void> openGeminiTutor(BuildContext context,
    {required Level level,
    required bool notebook,
    required String problem,
    required String Function() code,
    required int Function() fails,
    http.Client? client}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Gemini',
    barrierColor: Colors.black26,
    pageBuilder: (ctx, _, __) {
      final w = MediaQuery.of(ctx).size.width;
      return Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: w < 700 ? w : math.max(w * 0.5, 420),
          child: Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
            child: _TutorPanel(
                level: level,
                notebook: notebook,
                problem: problem,
                client: client,
                code: code,
                fails: fails),
          ),
        ),
      );
    },
    transitionBuilder: (_, a, __, child) => SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
      child: child,
    ),
  );
}

class _TutorPanel extends StatefulWidget {
  const _TutorPanel(
      {required this.level,
      required this.notebook,
      required this.problem,
      this.client,
      required this.code,
      required this.fails});
  final Level level;
  final bool notebook;
  final String problem;
  final http.Client? client;
  final String Function() code;
  final int Function() fails;

  @override
  State<_TutorPanel> createState() => _TutorPanelState();
}

class _TutorPanelState extends State<_TutorPanel> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _busy = false;

  List<({bool me, String text})> get _msgs => _chats.putIfAbsent(
      '${Cloud.instance.user?.id}/${Progress.instance.active?.id}/${widget.level.id}/${widget.notebook}',
      () => []);

  int get _asked => _msgs.where((m) => m.me).length;

  bool get _solutionOpen =>
      !widget.notebook &&
      widget.fails() >= kTutorFailsForSolution &&
      _asked >= kTutorAsksForSolution;

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty || _busy) return;
    _ctrl.clear();
    final msgs = _msgs;
    final notebook = widget.notebook;
    final levelId = widget.level.id;
    final player = (Cloud.instance.user?.id, Progress.instance.active?.id);
    setState(() {
      msgs.add((me: true, text: q));
      _busy = true;
    });
    _toBottom();
    final code = notebook ? null : widget.code();
    final sol = _solutionOpen ? refSolution(levelId) : null;
    final n = _asked;
    String a;
    String? concept;
    try {
      final token =
          Cloud.instance.client?.auth.currentSession?.accessToken ?? '';
      final post = widget.client?.post ?? http.post;
      final r = await post(
        Uri.parse('${Cloud.url}/functions/v1/tutor'),
        headers: {
          'Authorization': 'Bearer $token',
          'apikey': Cloud.anonKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          if (notebook)
            'mode': 'notebook'
          else ...{
            'problem': widget.problem,
            'code': code,
            'solution': sol,
          },
          'messages': [
            for (final m in msgs.skip(math.max(0, msgs.length - 16)))
              {
                'role': m.me ? 'user' : 'model',
                'text': m.text.substring(0, math.min(m.text.length, 2000))
              }
          ],
        }),
      ).timeout(const Duration(seconds: 45));
      final d = jsonDecode(r.body) as Map<String, dynamic>;
      if (notebook && d['mode'] == 'notebook') {
        concept = d['concept'] as String?;
      }
      // A legacy endpoint must not accidentally display a normal tutor answer.
      a = (!notebook || d['mode'] == 'notebook'
              ? d['text'] as String?
              : null) ??
          switch (d['error']) {
            'login' => 'Para hablar con Gemini tenés que entrar a tu cuenta.',
            'busy' =>
              'Gemini está ocupado (límite gratis). Probá en un minuto.',
            _ => 'Gemini no respondió. Probá de nuevo.',
          };
    } catch (_) {
      a = 'No me pude conectar con Gemini. Revisá internet y probá de nuevo.';
    }
    if (player == (Cloud.instance.user?.id, Progress.instance.active?.id)) {
      Cloud.instance.log('gemini_ask', levelId: levelId, data: {
        'q': q,
        'a': a,
        if (!notebook) 'code': code,
        'notebook': notebook,
        if (concept != null) 'concept': concept,
        'n': n,
        'solution_open': sol != null,
      });
    }
    msgs.add((me: false, text: a));
    if (!mounted) return;
    setState(() {
      _busy = false;
    });
    _toBottom();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut);
        }
      });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1E1E2E),
      elevation: 12,
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: const Text('✨', style: TextStyle(fontSize: 24)),
              title: const Text('Gemini, tu tutor',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(widget.notebook
                  ? 'Cuaderno de errores: conceptos sí; pistas extra, código y soluciones, no.'
                  : _solutionOpen
                      ? 'Si seguís trabado, ya te puede mostrar la solución.'
                      : 'Te guía con preguntas. No te da la solución.'),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(12),
                children: [
                  if (_msgs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(widget.notebook
                          ? '¿Qué idea querés entender mejor? Por ejemplo: «¿Por qué un if no repite?». En el cuaderno Gemini no ve el enunciado ni tu editor.'
                          : 'Contale qué no entendés o qué te sale mal. Gemini ya ve el problema y tu código.'),
                    ),
                  for (final m in _msgs) _bubble(m.me, m.text),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: LinearProgressIndicator(),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Escribí tu pregunta…',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _busy ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(bool me, String text) => Align(
        alignment: me ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: me ? const Color(0xFF3A5BA0) : const Color(0xFF2E2E42),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SelectableText(text),
        ),
      );
}

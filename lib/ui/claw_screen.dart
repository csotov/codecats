import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/claw.dart';
import '../data/worlds.dart';
import '../l10n.dart';
import '../services/claw.dart';
import '../services/cloud.dart';
import '../services/progress.dart';
import '../services/sfx.dart';
import 'level_intro.dart';

const _kInk = Color(0xFF12091C);
const _kCabinet = Color(0xFF2B1A4F);
const _kGold = Color(0xFFFFD86B);

const _kCatSprite = [
  '.ff......ff.',
  '.fff....fff.',
  'ffffffffffff',
  'ffmmffffmmff',
  'ffeeffffeeff',
  'ffeeffffeeff',
  'fffffnnfffff',
  'ffmffffffmff',
  '.ffffffffff.',
  '..ffffffff..',
];

const _kPawSprite = [
  '...ffff...',
  '...ffff...',
  '...ffff...',
  '.ffffffff.',
  'ffnffffnff',
  'ffnfnnfnff',
  '.fffnnfff.',
  '..f.ff.f..',
];

class _PixelPainter extends CustomPainter {
  _PixelPainter(this.rows, this.colors);
  final List<String> rows;
  final Map<String, Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final px =
        math.min(size.width / rows.first.length, size.height / rows.length);
    final dx = (size.width - px * rows.first.length) / 2;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final c = colors[rows[y][x]];
        if (c == null) continue;
        paint.color = c;
        canvas.drawRect(
            Rect.fromLTWH(dx + x * px, y * px, px + 0.5, px + 0.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PixelPainter old) =>
      old.rows != rows || old.colors != colors;
}

/// An 8-bit cat; a dark silhouette until it is [owned].
class PixelCat extends StatelessWidget {
  const PixelCat(this.cat, {super.key, this.size = 48, this.owned = true});
  final ClawCat cat;
  final double size;
  final bool owned;

  @override
  Widget build(BuildContext context) {
    const shade = Color(0xFF3A2A5C);
    return CustomPaint(
      size: Size(size, size * _kCatSprite.length / _kCatSprite.first.length),
      painter: _PixelPainter(
          _kCatSprite,
          owned
              ? {
                  'f': Color(cat.fur),
                  'm': Color(cat.mark),
                  'e': Color(cat.eye),
                  'n': const Color(0xFFFF8FB1),
                }
              : const {'f': shade, 'm': shade, 'e': shade, 'n': shade}),
    );
  }
}

TextStyle _pixel(double size, [Color color = Colors.white]) => TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w900,
    fontSize: size,
    letterSpacing: 1,
    color: color);

/// The claw machine: pull for code pieces, forge recipes and open
/// legendary problems.
class ClawScreen extends StatefulWidget {
  const ClawScreen({super.key, this.rnd, this.instant = false});
  final math.Random? rnd;

  /// Skips the reel animation (tests, reduced motion).
  final bool instant;

  @override
  State<ClawScreen> createState() => _ClawScreenState();
}

class _ClawScreenState extends State<ClawScreen>
    with SingleTickerProviderStateMixin {
  late final math.Random _rnd = widget.rnd ?? math.Random();
  late final AnimationController _paw = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 500));
  Timer? _spin;
  List<String> _reels = const ['for', 'if', 'cout'];
  int _stopped = 3;
  bool _busy = false;
  ClawPull? _last;

  @override
  void initState() {
    super.initState();
    Sfx.cozy();
    Cloud.instance
        .log('claw_open', data: {'left': Progress.instance.clawPullsLeft});
  }

  @override
  void dispose() {
    _spin?.cancel();
    _paw.dispose();
    super.dispose();
  }

  Future<void> _pull() async {
    if (_busy) return;
    final p = Progress.instance;
    final r = p.clawPull(_rnd);
    if (r == null) return;
    final c = p.claw;
    Cloud.instance.log('claw_pull', data: {
      'kind': r.kind.name,
      'topic': r.topic,
      'pieces': r.pieces,
      if (r.cat != null) 'cat': r.cat,
      'n': c.pulls,
    });
    final instant = widget.instant || MediaQuery.disableAnimationsOf(context);
    setState(() {
      _busy = true;
      _last = null;
      _stopped = instant ? 3 : 0;
      if (instant) _reels = r.reels;
    });
    if (!instant) {
      final pool = Claw.topicsFor(p.clawWorlds);
      var tick = 0;
      final done = Completer<void>();
      _paw.forward(from: 0);
      _spin = Timer.periodic(const Duration(milliseconds: 90), (t) {
        tick++;
        final stopped = tick < 8 ? 0 : math.min(3, (tick - 8) ~/ 5 + 1);
        setState(() {
          _stopped = stopped;
          _reels = [
            for (var i = 0; i < 3; i++)
              i < stopped ? r.reels[i] : pool[_rnd.nextInt(pool.length)].id
          ];
        });
        if (stopped == 3) {
          t.cancel();
          done.complete();
        }
      });
      await done.future;
      if (!mounted) return;
      _paw.reverse();
    }
    setState(() => _last = r);
    if (r.kind == ClawKind.triple) {
      await _ask(r.topic);
    } else if (r.kind == ClawKind.cat) {
      Sfx.victory();
      await _showCat(clawCat(r.cat!), r.newCat);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _ask(String topic) async {
    final l = L.instance;
    final qs = kClawQuestions[topic]!;
    final q = qs[_rnd.nextInt(qs.length)];
    int? chosen;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(builder: (context, set) {
        final right = chosen == q.right;
        return AlertDialog(
          backgroundColor: _kCabinet,
          title: Text(
              l.pick('¡Tres iguales! Respondé y la pieza será dorada',
                  'Three in a row! Answer and the piece turns golden'),
              style: _pixel(15, _kGold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.pick(q.qEs, q.qEn),
                    style: const TextStyle(
                        fontFamily: 'monospace', fontSize: 15, height: 1.4)),
                const SizedBox(height: 12),
                for (final (i, o) in q.options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      key: ValueKey('claw-opt-$i'),
                      style: OutlinedButton.styleFrom(
                          backgroundColor: chosen == null
                              ? null
                              : i == q.right
                                  ? Colors.green.withValues(alpha: 0.35)
                                  : i == chosen
                                      ? Colors.red.withValues(alpha: 0.35)
                                      : null),
                      onPressed: chosen != null
                          ? null
                          : () {
                              Progress.instance.claw
                                  .answer(topic, i == q.right);
                              Progress.instance.clawSaved();
                              Cloud.instance.log('claw_quiz', data: {
                                'topic': topic,
                                'right': i == q.right,
                              });
                              if (i == q.right) Sfx.victory();
                              set(() => chosen = i);
                            },
                      child: Text(l.pick(o, kClawOptionEn[o] ?? o),
                          style: const TextStyle(
                              fontFamily: 'monospace', color: Colors.white)),
                    ),
                  ),
                if (chosen != null) ...[
                  Text(
                      right
                          ? l.pick('¡Correcto! Pieza dorada: vale 3.',
                              'Correct! Golden piece: worth 3.')
                          : l.pick('Casi. Te quedás con una pieza común.',
                              'Almost. You keep one regular piece.'),
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: right ? _kGold : Colors.white)),
                  const SizedBox(height: 6),
                  Text(l.pick(q.whyEs, q.whyEn)),
                ],
              ],
            ),
          ),
          actions: [
            if (chosen != null)
              FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l.pick('Seguir', 'Continue'))),
          ],
        );
      }),
    );
  }

  Future<void> _showCat(ClawCat cat, bool fresh) {
    final l = L.instance;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kCabinet,
        title: Text(
            fresh
                ? l.pick('¡Gatito 8 bits nuevo!', 'New 8-bit kitten!')
                : l.pick('¡Gatito repetido!', 'Repeated kitten!'),
            style: _pixel(16, _kGold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          PixelCat(cat, size: 132),
          const SizedBox(height: 10),
          Text(l.pick(cat.nameEs, cat.nameEn), style: _pixel(18)),
          if (!fresh)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.pick(
                  'Ya lo tenías: ganás ${Claw.kDupPulls} tiradas extra.',
                  'You already had it: you get ${Claw.kDupPulls} extra pulls.')),
            ),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.pick('¡Genial!', 'Great!'))),
        ],
      ),
    );
  }

  void _forge(ClawRecipe r) {
    final p = Progress.instance;
    if (!p.claw.forge(r)) return;
    p.clawSaved();
    Cloud.instance.log('claw_forge', levelId: r.levelId);
    Sfx.victory();
    _open(r);
  }

  void _open(ClawRecipe r) =>
      Navigator.push(context, levelRoute(levelById(r.levelId)!));

  @override
  Widget build(BuildContext context) {
    final l = L.instance;
    return ListenableBuilder(
      listenable: Progress.instance,
      builder: (context, _) {
        final p = Progress.instance;
        final c = p.claw;
        final worlds = p.clawWorlds;
        final left = p.clawPullsLeft;
        final goal = c.target(worlds);
        return Scaffold(
          backgroundColor: _kInk,
          appBar: AppBar(
              title: Text(l.pick('La garra de Miaurício', "Miaurício's claw"))),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
                children: [
                  _machine(l, left),
                  const SizedBox(height: 10),
                  _result(l),
                  const SizedBox(height: 10),
                  _pity(l, c),
                  const SizedBox(height: 16),
                  _title(l.pick('TUS PIEZAS', 'YOUR PIECES')),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final t in Claw.topicsFor(worlds))
                      _chip(t, '×${c.pieces(t.id)}',
                          dim: c.pieces(t.id) == 0, golden: c.golden(t.id) > 0),
                  ]),
                  const SizedBox(height: 16),
                  _title(l.pick('RECETARIO', 'RECIPE BOOK')),
                  for (final r in kClawRecipes)
                    _recipe(l, p, c, r, worlds, r == goal),
                  const SizedBox(height: 16),
                  _title(l.pick('GATITOS 8 BITS', '8-BIT KITTENS')),
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final cat in kClawCats) _catTile(l, p, c, cat),
                  ]),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _title(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(s, style: _pixel(14, _kGold)));

  Widget _chip(ClawTopic t, String tail,
          {bool dim = false, bool golden = false}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: Color(t.color).withValues(alpha: dim ? 0.12 : 0.28),
            border: Border.all(
                color: golden ? _kGold : Color(t.color).withValues(alpha: 0.8),
                width: 2)),
        child: Text('${t.label} $tail${golden ? ' ★' : ''}',
            style: _pixel(13, dim ? Colors.white54 : Colors.white)),
      );

  Widget _machine(L l, int left) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: _kCabinet, border: Border.all(color: _kGold, width: 4)),
      child: Column(children: [
        SizedBox(
          height: 74,
          child: AnimatedBuilder(
            animation: _paw,
            builder: (_, __) => Align(
              alignment:
                  Alignment(0, -1 + 2 * Curves.easeIn.transform(_paw.value)),
              child: CustomPaint(
                size: const Size(50, 40),
                painter: _PixelPainter(_kPawSprite, const {
                  'f': Color(0xFFFF9F4D),
                  'n': Color(0xFFFF8FB1),
                }),
              ),
            ),
          ),
        ),
        Row(children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Container(
                key: ValueKey('claw-reel-$i'),
                height: 84,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: _kInk,
                    border: Border.all(
                        color: i < _stopped ? _kGold : Colors.white24,
                        width: 3)),
                child: _reels[i] == 'cat'
                    ? PixelCat(clawCat(_last?.cat ?? 'pixel'), size: 54)
                    : FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(clawTopic(_reels[i]).label,
                              style: _pixel(
                                  26, Color(clawTopic(_reels[i]).color))),
                        ),
                      ),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            key: const ValueKey('claw-pull'),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF4D6D),
                disabledBackgroundColor: Colors.white12,
                shape: const RoundedRectangleBorder()),
            onPressed: _busy || left <= 0 ? null : _pull,
            child: Text(
                left > 0
                    ? l.pick(
                        '¡BAJAR LA GARRA! · $left', 'DROP THE CLAW! · $left')
                    : l.pick('SIN TIRADAS', 'NO PULLS LEFT'),
                style: _pixel(16)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
            l.pick(
                '${Claw.kFreePerDay} tiradas gratis por día · +${Claw.kWinPulls} por cada nivel nuevo que ganes · +${Claw.kNotebookPulls} por cada nivel del cuaderno de errores',
                '${Claw.kFreePerDay} free pulls a day · +${Claw.kWinPulls} for each new level you win · +${Claw.kNotebookPulls} for each error-notebook level'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ]),
    );
  }

  Widget _result(L l) {
    final r = _last;
    if (r == null) {
      return Text(
          _busy
              ? '...'
              : l.pick('Cada tirada deja al menos una pieza de código.',
                  'Every pull leaves at least one code piece.'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70));
    }
    final t = clawTopic(r.topic).label;
    final text = switch (r.kind) {
      ClawKind.single =>
        l.pick('Ganaste 1 pieza de $t.', 'You got 1 $t piece.'),
      ClawKind.pair => l.pick('¡Dos iguales! Ganaste 2 piezas de $t.',
          'Two alike! You got 2 $t pieces.'),
      ClawKind.triple => l.pick('¡Tres iguales de $t!', 'Three $t in a row!'),
      ClawKind.cat => l.pick('¡Un gatito 8 bits! Y además 1 pieza de $t.',
          'An 8-bit kitten! Plus 1 $t piece.'),
    };
    return Text(text,
        key: const ValueKey('claw-result'),
        textAlign: TextAlign.center,
        style: _pixel(14, _kGold));
  }

  Widget _pity(L l, Claw c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
              value: (c.sinceCat / Claw.kPity).clamp(0.0, 1.0),
              minHeight: 10,
              color: _kGold,
              backgroundColor: Colors.white12),
          const SizedBox(height: 4),
          Text(
              l.pick(
                  'Gatito 8 bits asegurado en ${c.untilCat} ${c.untilCat == 1 ? 'tirada' : 'tiradas'} como máximo',
                  '8-bit kitten guaranteed within ${c.untilCat} ${c.untilCat == 1 ? 'pull' : 'pulls'}'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      );

  Widget _recipe(L l, Progress p, Claw c, ClawRecipe r, int worlds, bool goal) {
    final box = BoxDecoration(
        color: _kCabinet,
        border: Border.all(color: goal ? _kGold : Colors.white24, width: 2));
    if (!Claw.known(r, worlds)) {
      final w = r.needs.keys.map((t) => clawTopic(t).world).reduce(math.max);
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: box,
        child: Row(children: [
          const Icon(Icons.lock_outline, color: Colors.white38),
          const SizedBox(width: 8),
          Expanded(
              child: Text(
                  l.pick('??? · Se descubre en el mundo $w',
                      '??? · Discovered in world $w'),
                  style: _pixel(13, Colors.white54))),
        ]),
      );
    }
    final solved = p.levels[r.levelId]?.solved == true;
    final forged = c.forged(r);
    final level = levelById(r.levelId)!;
    return Container(
      key: ValueKey('claw-recipe-${r.levelId}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: box,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          PixelCat(clawCat(r.cat), size: 34, owned: solved),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(l.pick(r.nameEs, r.nameEn), style: _pixel(14)),
                Text(
                    forged
                        ? l.pick(level.titleEs, level.titleEn)
                        : l.pick('Abre un problema legendario',
                            'Opens a legendary problem'),
                    style:
                        const TextStyle(fontSize: 12, color: Colors.white70)),
              ])),
          if (solved) const Icon(Icons.check_circle, color: Colors.greenAccent),
        ]),
        const SizedBox(height: 8),
        if (!forged)
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final e in r.needs.entries)
              _chip(clawTopic(e.key),
                  '${math.min(c.pieces(e.key), e.value)}/${e.value}',
                  dim: c.pieces(e.key) < e.value),
          ]),
        if (forged || c.canForge(r))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: solved ? Colors.white24 : _kGold,
                  foregroundColor: solved ? Colors.white : Colors.black,
                  shape: const RoundedRectangleBorder()),
              onPressed: () => forged ? _open(r) : _forge(r),
              child: Text(!forged
                  ? l.pick('Forjar y abrir el problema',
                      'Forge and open the problem')
                  : solved
                      ? l.pick('Volver a jugar', 'Play again')
                      : l.pick('Resolver el problema legendario',
                          'Solve the legendary problem')),
            ),
          ),
      ]),
    );
  }

  Widget _catTile(L l, Progress p, Claw c, ClawCat cat) {
    final owned = cat.legend
        ? kClawRecipes
            .any((r) => r.cat == cat.id && p.levels[r.levelId]?.solved == true)
        : c.hasCat(cat.id);
    return SizedBox(
      width: 76,
      child: Column(children: [
        PixelCat(cat, size: 56, owned: owned),
        const SizedBox(height: 4),
        Text(
            owned
                ? l.pick(cat.nameEs, cat.nameEn)
                : cat.legend
                    ? l.pick('Legendario', 'Legendary')
                    : '???',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 11, color: owned ? Colors.white : Colors.white54)),
      ]),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n.dart';
import '../data/profe_talks.dart';
import '../services/progress.dart';
import '../services/sfx.dart';
import '../services/speech.dart';
import '../data/complexity.dart';
import 'theme.dart';

/// Profe Miaurício Bigotes: the cat teacher who gives hints, explains
/// failed battles and runs the step-by-step tutorial.
class Professor {
  Professor._();

  static String get name => 'Profe Miaurício Bigotes';

  static String _metKey() =>
      'codecats_profe_met_${Progress.instance.active?.id ?? 'default'}';

  /// True the first time per profile; marks the professor as met.
  static Future<bool> firstMeeting() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_metKey()) ?? false) return false;
      await prefs.setBool(_metKey(), true);
      return true;
    } catch (_) {
      return false;
    }
  }

  static List<String> introLines() {
    final l = L.instance;
    return [
      l.pick(
          '¡Miau! Soy el $name, doctor en Ciencias de la Computación '
              'y en siestas de 16 horas.',
          'Meow! I am $name, PhD in Computer Science and in 16-hour naps.'),
      l.pick(
          'Voy a ser tu profe. Cuando te trabes, te doy pistas por '
              '10 Miaudólares. ¡Los buenos consejos no son gratis, miau!',
          'I will be your teacher. When you get stuck, I sell hints for '
              '10 Meowdollars. Good advice is not free, meow!'),
      l.pick(
          'Y si fallás 3 veces, te muestro paso a paso qué hacer. '
              '¡Afilá las garras y a programar!',
          'And if you fail 3 times, I will show you step by step what to '
              'do. Sharpen your claws and let\'s code!'),
    ];
  }
}

/// Someone who talks through a [SpeechBubble].
class Speaker {
  const Speaker({
    required this.name,
    required this.label,
    required this.asset,
    required this.color,
    required this.border,
  });
  final String name;
  final String label;
  final String asset;
  final Color color;
  final Color border;

  static const profe = Speaker(
    name: 'Profe Miaurício Bigotes',
    label: 'Profe Miaurício',
    asset: 'assets/profe.png',
    color: AppTheme.accent2,
    border: AppTheme.accent,
  );

  static const boss = Speaker(
    name: 'Lord Zarpazo',
    label: 'Lord Zarpazo',
    asset: 'assets/boss.png',
    color: Color(0xFFFF4D4D),
    border: Color(0xFFFF4D4D),
  );
}

/// What the professor says when a Big O class first becomes relevant.
List<String> bigOLesson(BigO bo, {List<String>? lines}) => [
      L.instance.pick(
          '¡Momento de ciencia! Este nivel es ${bo.notation}, complejidad '
              '${bo.name}. Te explico qué significa.',
          'Science time! This level is ${bo.notation}, ${bo.name} '
              'complexity. Let me explain.'),
      ...(lines ?? bo.lines),
      L.instance.pick(
          'Vas a ver la nota "Big O" arriba de cada misión. Tocala cuando '
              'quieras que te lo repita.',
          'You will see the "Big O" note above every mission. Tap it any '
              'time you want me to repeat this.'),
    ];

/// A fresh phrasing of a Big O class, never the same one twice in a row.
List<String> bigOVariantLines(BigO bo) {
  final vs = kBigOVariants[bo.id];
  if (vs == null || vs.isEmpty) return bo.lines;
  return vs[Progress.instance.nextRot('bo_${bo.id}', vs.length)].lines;
}

/// What the professor says after a check question: a new detail when
/// the answer was right, a different explanation when it was wrong.
List<String> bigORecap(BigO bo, {required bool right}) => [
      right
          ? L.instance.pick(
              '¡Correcto! Ya lo tenés. Te sumo un detalle nuevo sobre '
                  '${bo.notation}:',
              'Correct! You have got it. Here is a new detail about '
                  '${bo.notation}:')
          : L.instance.pick('Casi. No pasa nada: te lo explico de otra manera.',
              'Almost. No problem: let me explain it another way.'),
      ...bigOVariantLines(bo),
    ];

/// Pick the next check question for a Big O class, or null if none.
ProfeQuiz? bigOQuiz(BigO bo) {
  final qs = kBigOQuiz[bo.id];
  if (qs == null || qs.isEmpty) return null;
  return qs[Progress.instance.nextRot('qz_${bo.id}', qs.length)];
}

/// A short mindset talk for [ev], rotating through the bank.
List<String> mentalTalk(MentalEvent ev) {
  final list = kMentalTalks[ev]!;
  final i = Progress.instance.nextRot('mt_${ev.name}', list.length);
  return L.instance.pick(list[i][0], list[i][1]).split('\n');
}

/// The world boss: an angry cat who taunts you.
class Boss {
  Boss._();
  static String fleeLine() => L.instance.pick(
      '¡¿Te vas?! ¡Jajaja, huiste! Volvé cuando te animes, gatito... miau.',
      'Leaving?! Hahaha, you fled! Come back when you dare, kitty... meow.');

  static List<String> introLines() => L.instance.isEs
      ? [
          '¡Jajaja! Así que vos sos el "héroe"... Soy Lord Zarpazo, el '
              'jefe de este mundo.',
          'No podrás vencerme. Este reto es muy difícil para vos, jajaja.',
          'Andá a jugar con tu profe de bigotes. Acá se viene la paliza.',
        ]
      : [
          'Hahaha! So you are the "hero"... I am Lord Zarpazo, the boss '
              'of this world.',
          'You cannot beat me. This challenge is way too hard for you, hahaha.',
          'Go play with your moustached teacher. A beating is coming.',
        ];

  static String failTaunt(int fails) {
    final es = [
      '¡Jajaja! ¿Eso es todo? Te lo dije: muy difícil para vos.',
      '¿Otra vez? Me estoy aburriendo de ganarte, jajaja.',
      'Mirá que insistís... pero este nivel es MÍO. ¡Jajaja!',
    ];
    final en = [
      'Hahaha! Is that all? I told you: way too hard for you.',
      'Again? I am getting bored of beating you, hahaha.',
      'You do keep trying... but this level is MINE. Hahaha!',
    ];
    final i = fails % es.length;
    return L.instance.pick(es[i], en[i]);
  }

  static String defeatLine() => L.instance.pick(
      '¡¿QUÉ?! ¡Imposible! ¡Me venciste! ...Esto no termina acá, miau.',
      'WHAT?! Impossible! You beat me! ...This is not over, meow.');

  static String replyLabel() => L.instance.pick('¡Vas a ver!', 'We\'ll see!');
}

/// The professor: Chemistry Cat with glasses and bow tie. Idle he
/// stays still; while [talking] he hops and wiggles.
class ProfessorAvatar extends StatefulWidget {
  const ProfessorAvatar(
      {super.key,
      this.size = 72,
      this.talking = false,
      this.speaker = Speaker.profe});
  final double size;
  final bool talking;
  final Speaker speaker;

  /// True while a level of the water world is open: the professor wears
  /// swim goggles over his glasses instead of a seasonal hat.
  static final underwater = ValueNotifier<bool>(false);

  @override
  State<ProfessorAvatar> createState() => _ProfessorAvatarState();
}

class _ProfessorAvatarState extends State<ProfessorAvatar>
    with SingleTickerProviderStateMixin {
  // Only animate while talking: on the web every animation frame redraws
  // the whole canvas, so a forever-bobbing avatar kept the level screen
  // (and its code editor) busy at 60 fps.
  late final AnimationController _t = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ProfessorAvatar old) {
    super.didUpdateWidget(old);
    if (old.talking != widget.talking) _sync();
  }

  void _sync() {
    if (widget.talking) {
      if (!_t.isAnimating) _t.repeat();
    } else {
      _t.stop();
      _t.value = 0;
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final photo = Image.asset(widget.speaker.asset,
        width: s,
        height: s,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium);
    final wet =
        widget.speaker == Speaker.profe && ProfessorAvatar.underwater.value;
    final img = wet
        ? SizedBox.square(
            dimension: s,
            child: Stack(children: [
              photo,
              Positioned.fill(
                  child: CustomPaint(painter: const _GogglesPainter())),
            ]),
          )
        : widget.speaker == Speaker.profe && DateTime.now().month == 12
            ? SizedBox.square(
                dimension: s,
                child: Stack(children: [
                  // Shrink the photo so the hat fits inside the square and
                  // never gets clipped by cards or rows.
                  Positioned(
                    left: s * 0.11,
                    top: s * 0.22,
                    width: s * 0.78,
                    height: s * 0.78,
                    child: photo,
                  ),
                  Positioned(
                    left: s * 0.29,
                    top: 0,
                    width: s * 0.42,
                    height: s * 0.36,
                    child: const CustomPaint(painter: _SantaHatPainter()),
                  ),
                ]),
              )
            : photo;
    return RepaintBoundary(
        child: AnimatedBuilder(
      animation: _t,
      child: img,
      builder: (_, child) {
        final v = _t.value * 2 * math.pi;
        final double dy;
        final double tilt;
        if (widget.talking) {
          dy = -(math.sin(v * 6).abs()) * widget.size * 0.06;
          tilt = math.sin(v * 3) * 0.05;
        } else {
          dy = math.sin(v) * widget.size * 0.02;
          tilt = 0;
        }
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: tilt, child: child),
        );
      },
    ));
  }
}

/// Swim goggles resting on the forehead, just above the glasses of
/// assets/profe.png (glasses sit at about x 31–64%, y 14–27%).
class _GogglesPainter extends CustomPainter {
  const _GogglesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final strap = Paint()
      ..color = const Color(0xFF1E88E5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.035
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(w * 0.27, h * 0.10), Offset(w * 0.69, h * 0.10), strap);
    final rim = Paint()
      ..color = const Color(0xFFFFB300)
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.022;
    final glass = Paint()..color = const Color(0x8840C4FF);
    for (final cx in [0.40, 0.56]) {
      final r = Rect.fromCenter(
          center: Offset(w * cx, h * 0.095), width: w * 0.14, height: h * 0.09);
      canvas.drawOval(r, glass);
      canvas.drawOval(r, rim);
      canvas.drawCircle(Offset(w * (cx - 0.03), h * 0.08), w * 0.018,
          Paint()..color = const Color(0xCCFFFFFF));
    }
    canvas.drawLine(Offset(w * 0.47, h * 0.095), Offset(w * 0.49, h * 0.095),
        rim..strokeWidth = h * 0.02);
  }

  @override
  bool shouldRepaint(_GogglesPainter old) => false;
}

class _SantaHatPainter extends CustomPainter {
  const _SantaHatPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final hat = Paint()..color = const Color(0xFFD43B46);
    final cone = Path()
      ..moveTo(w * 0.18, h * 0.80)
      ..quadraticBezierTo(w * 0.40, h * 0.30, w * 0.52, h * 0.02)
      ..quadraticBezierTo(w * 0.62, h * 0.10, w * 0.86, h * 0.14)
      ..quadraticBezierTo(w * 0.66, h * 0.30, w * 0.80, h * 0.80)
      ..close();
    canvas.drawPath(cone, hat);
    final trim = Paint()..color = Colors.white;
    canvas.drawRRect(
        RRect.fromLTRBR(
            w * .13, h * .73, w * .85, h * .96, Radius.circular(h * .12)),
        trim);
    canvas.drawCircle(Offset(w * 0.86, h * 0.14), w * 0.12, trim);
  }

  @override
  bool shouldRepaint(_SantaHatPainter old) => false;
}

/// A comic speech bubble whose tail points left (at the speaker).
/// Text appears letter by letter; a tap shows it all at once.
class SpeechBubble extends StatefulWidget {
  const SpeechBubble({
    super.key,
    required this.text,
    this.typewriter = true,
    this.footer,
    this.onTyped,
    this.color = AppTheme.accent,
  });
  final String text;
  final bool typewriter;
  final Widget? footer;
  final VoidCallback? onTyped;
  final Color color;

  @override
  State<SpeechBubble> createState() => _SpeechBubbleState();
}

class _SpeechBubbleState extends State<SpeechBubble> {
  Timer? _timer;
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(SpeechBubble old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _start();
  }

  void _start() {
    _timer?.cancel();
    if (!widget.typewriter) {
      _shown = widget.text.length;
      return;
    }
    _shown = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 18), (t) {
      if (!mounted) return;
      setState(() => _shown = math.min(widget.text.length, _shown + 2));
      if (_shown >= widget.text.length) {
        t.cancel();
        widget.onTyped?.call();
      }
    });
  }

  void _finish() {
    if (_shown >= widget.text.length) return;
    _timer?.cancel();
    setState(() => _shown = widget.text.length);
    widget.onTyped?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _finish,
      child: CustomPaint(
        painter: _BubblePainter(widget.color),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  // Reserve the full height so the bubble does not grow.
                  Opacity(opacity: 0, child: Text(widget.text, style: _style)),
                  Text(widget.text.substring(0, _shown), style: _style),
                ],
              ),
              if (widget.footer != null) ...[
                const SizedBox(height: 8),
                widget.footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  static const _style = TextStyle(
      color: Color(0xFF241433),
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600);
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = 12.0;
    final body = RRect.fromRectAndRadius(
        Rect.fromLTWH(tail, 0, size.width - tail, size.height),
        const Radius.circular(16));
    final ty = math.min(30.0, size.height / 2);
    final path = Path()
      ..addRRect(body)
      ..moveTo(tail + 1, ty - 9)
      ..lineTo(0, ty + 4)
      ..lineTo(tail + 1, ty + 7)
      ..close();
    canvas.drawShadow(path, Colors.black, 4, false);
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFF6FF));
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color);
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.color != color;
}

/// Avatar + name + speech bubble, side by side.
/// Professor texts this long are also read aloud.
const kVoiceMinChars = 80;

class ProfessorSays extends StatefulWidget {
  const ProfessorSays({
    super.key,
    required this.text,
    this.footer,
    this.avatarSize = 64,
    this.typewriter = true,
    this.speaker = Speaker.profe,
    this.voice,
  });
  final String text;

  /// Read aloud too; by default only long texts ([kVoiceMinChars]+).
  final bool? voice;
  final Widget? footer;
  final double avatarSize;
  final bool typewriter;
  final Speaker speaker;

  @override
  State<ProfessorSays> createState() => _ProfessorSaysState();
}

class _ProfessorSaysState extends State<ProfessorSays> {
  late bool _talking = widget.typewriter;
  bool _spoke = false;

  bool get _voice => widget.voice ?? widget.text.length >= kVoiceMinChars;

  void _say() {
    if (!_voice || Sfx.muted) return;
    _spoke = true;
    speak(widget.text.replaceAll('`', ''),
        lang: L.instance.pick('es-419', 'en-US'));
  }

  @override
  void initState() {
    super.initState();
    _say();
  }

  @override
  void didUpdateWidget(ProfessorSays old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      if (widget.typewriter) _talking = true;
      _say();
    }
  }

  @override
  void dispose() {
    if (_spoke) stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: widget.speaker.name,
          child: Column(
            children: [
              ProfessorAvatar(
                  size: widget.avatarSize,
                  talking: _talking,
                  speaker: widget.speaker),
              SizedBox(
                width: widget.avatarSize + 16,
                child: Text(widget.speaker.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: widget.speaker.color)),
              ),
              if (_voice)
                Tooltip(
                  message:
                      L.instance.pick('Escuchar o callar', 'Listen or stop'),
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    onPressed: () {
                      if (isSpeaking()) {
                        stopSpeaking();
                        return;
                      }
                      _spoke = true;
                      speak(widget.text.replaceAll('`', ''),
                          lang: L.instance.pick('es-419', 'en-US'));
                    },
                    icon: const Icon(Icons.volume_up),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: SpeechBubble(
            text: widget.text,
            typewriter: widget.typewriter,
            footer: widget.footer,
            color: widget.speaker.border,
            onTyped: () {
              if (mounted) setState(() => _talking = false);
            },
          ),
        ),
      ],
    );
  }
}

/// Full-screen "conversation" with the professor, one line at a time,
/// like talking to a character in an RPG.
class ProfessorDialog {
  static Future<void> show(BuildContext context, List<String> lines,
      {Speaker speaker = Speaker.profe,
      String? lastLabel,
      void Function(int line)? onLine}) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      transitionDuration: const Duration(milliseconds: 280),
      transitionBuilder: (_, a, __, child) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
          child: child,
        ),
      ),
      pageBuilder: (_, __, ___) => _ConversationView(
          lines: lines, speaker: speaker, lastLabel: lastLabel, onLine: onLine),
    );
  }
}

/// The professor asks a two-option check question; resolves to whether
/// the answer was right (null if dismissed).
class ProfessorQuizDialog {
  static Future<bool?> show(BuildContext context, ProfeQuiz quiz,
      {String? intro}) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      transitionDuration: const Duration(milliseconds: 280),
      transitionBuilder: (_, a, __, child) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
          child: child,
        ),
      ),
      pageBuilder: (_, __, ___) => _QuizView(quiz: quiz, intro: intro),
    );
  }
}

class _QuizView extends StatefulWidget {
  const _QuizView({required this.quiz, this.intro});
  final ProfeQuiz quiz;
  final String? intro;

  @override
  State<_QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<_QuizView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final l = L.instance;
    final q = widget.quiz;
    final right = _picked == q.answer;
    final text = _picked == null
        ? '${widget.intro ?? l.pick('Pregunta rápida antes de repetir:', 'Quick question before I repeat:')}\n${q.question}'
        : '${right ? '✅' : '❌'} ${q.why}';
    return Material(
      color: Colors.black.withValues(alpha: 0.78),
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.sizeOf(context).height * 0.22, 20, 20),
              child: ProfessorSays(
                key: ValueKey(_picked),
                text: text,
                avatarSize: 110,
                footer: _picked == null
                    ? Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < q.options.length; i++)
                            Tooltip(
                              message: l.t('tip_quiz_option'),
                              child: FilledButton.tonal(
                                autofocus: i == 0,
                                onPressed: () => setState(() => _picked = i),
                                child: Text(q.options[i]),
                              ),
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          const Spacer(),
                          Tooltip(
                            message: l.t('tip_profe_done'),
                            child: FilledButton(
                              autofocus: true,
                              onPressed: () => Navigator.of(context).pop(right),
                              child: Text(l.t('profe_go')),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationView extends StatefulWidget {
  const _ConversationView(
      {required this.lines,
      required this.speaker,
      this.lastLabel,
      this.onLine});
  final List<String> lines;
  final Speaker speaker;
  final String? lastLabel;
  final void Function(int line)? onLine;

  @override
  State<_ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<_ConversationView> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    widget.onLine?.call(0);
  }

  void _next() {
    if (_i < widget.lines.length - 1) {
      setState(() => _i++);
      widget.onLine?.call(_i);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.instance;
    final last = _i == widget.lines.length - 1;
    final boss = widget.speaker == Speaker.boss;
    return GestureDetector(
      // Tapping outside the bubble cancels the talk (and its voice).
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(),
      child: Material(
        // Own dim layer so the character always stands out, boss in red.
        color: (boss ? const Color(0xFF3A0008) : Colors.black)
            .withValues(alpha: 0.78),
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    20, MediaQuery.sizeOf(context).height * 0.22, 20, 20),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: ProfessorSays(
                    key: ValueKey(_i),
                    text: widget.lines[_i],
                    voice: true,
                    avatarSize: 110,
                    speaker: widget.speaker,
                    footer: Row(
                      children: [
                        Text('${_i + 1}/${widget.lines.length}',
                            style: const TextStyle(
                                color: Color(0xFF7A6390), fontSize: 12)),
                        const Spacer(),
                        Tooltip(
                          message:
                              l.t(last ? 'tip_profe_done' : 'tip_profe_next'),
                          child: FilledButton(
                            autofocus: true,
                            onPressed: _next,
                            child: Text(last
                                ? (widget.lastLabel ?? l.t('profe_go'))
                                : l.t('profe_next')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One step of the spotlight tutorial: highlight [target], explain it.
class TutorialStep {
  const TutorialStep(this.target, this.text);
  final GlobalKey target;
  final String text;
}

/// Game-style tutorial: everything is dimmed and blurred except the
/// widget that matters right now, while the professor explains it.
class SpotlightTutorial {
  static Future<void> show(BuildContext context, List<TutorialStep> steps) {
    final valid = steps.where((s) => s.target.currentContext != null).toList();
    if (valid.isEmpty) return Future.value();
    return Navigator.of(context).push(PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, __, ___) => _SpotlightView(steps: valid),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ));
  }
}

class _SpotlightView extends StatefulWidget {
  const _SpotlightView({required this.steps});
  final List<TutorialStep> steps;

  @override
  State<_SpotlightView> createState() => _SpotlightViewState();
}

class _SpotlightViewState extends State<_SpotlightView>
    with SingleTickerProviderStateMixin {
  int _i = 0;
  Rect? _hole;
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus());
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _focus() async {
    final ctx = widget.steps[_i].target.currentContext;
    if (ctx == null) return;
    setState(() => _hole = null);
    await Scrollable.ensureVisible(ctx,
        alignment: 0.2,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    if (!mounted || !ctx.mounted) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final r = box.localToGlobal(Offset.zero) & box.size;
    setState(() => _hole = r.inflate(6));
  }

  void _next() {
    if (_i < widget.steps.length - 1) {
      setState(() => _i++);
      _focus();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.instance;
    final screen = MediaQuery.of(context).size;
    final hole = _hole;
    final last = _i == widget.steps.length - 1;
    final bubble = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ProfessorSays(
        key: ValueKey(_i),
        text: widget.steps[_i].text,
        avatarSize: 76,
        footer: Row(
          children: [
            Text('${_i + 1}/${widget.steps.length}',
                style: const TextStyle(color: Color(0xFF7A6390), fontSize: 12)),
            const Spacer(),
            if (!last)
              Tooltip(
                message: l.t('tip_tutorial_skip'),
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.t('tutorial_skip')),
                ),
              ),
            Tooltip(
              message: l.t(last ? 'tip_profe_done' : 'tip_profe_next'),
              child: FilledButton(
                autofocus: true,
                onPressed: _next,
                child: Text(l.t(last ? 'tutorial_done' : 'profe_next')),
              ),
            ),
          ],
        ),
      ),
    );

    // Put the professor where there is more room: below or above the hole.
    final below = hole == null || hole.center.dy < screen.height / 2;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: _InverseHole(hole),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(color: Colors.black.withValues(alpha: 0.62)),
              ),
            ),
          ),
          if (hole != null)
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) => Positioned.fromRect(
                rect: hole.inflate(2 + _pulse.value * 4),
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.accent2, width: 3),
                      boxShadow: [
                        BoxShadow(
                            color: AppTheme.accent2.withValues(alpha: 0.5),
                            blurRadius: 18,
                            blurStyle: BlurStyle.outer),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            top: below
                ? math.min((hole?.bottom ?? screen.height * 0.3) + 14,
                    screen.height - 230)
                : null,
            bottom: below
                ? null
                : math.min(screen.height - hole.top + 14, screen.height - 230),
            child: Center(child: bubble),
          ),
        ],
      ),
    );
  }
}

class _InverseHole extends CustomClipper<Path> {
  _InverseHole(this.hole);
  final Rect? hole;

  @override
  Path getClip(Size size) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (hole != null) {
      p.addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(16)));
    }
    return p;
  }

  @override
  bool shouldReclip(_InverseHole old) => old.hole != hole;
}

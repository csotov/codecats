import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

const _openClaw = [
  '......c......',
  '....ggggg....',
  '...gGGGGGg...',
  '...ggggggg...',
  '..g.......g..',
  '.g.........g.',
  'g...........g',
  'gg.........gg',
];

const _closedClaw = [
  '......c......',
  '....ggggg....',
  '...gGGGGGg...',
  '...ggggggg...',
  '....g...g....',
  '....g...g....',
  '.....g.g.....',
  '.....ggg.....',
];

const _clawColors = {
  'c': Color(0xFF3A3F55),
  'g': Color(0xFFC9D1E0),
  'G': Color(0xFFFF4D6D),
};

class PixelPainter extends CustomPainter {
  PixelPainter(this.rows, this.colors);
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
  bool shouldRepaint(PixelPainter old) =>
      old.rows != rows || old.colors != colors;
}

class _CablePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = _clawColors['c']!
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_CablePainter old) => false;
}

class ClawCatSticker extends StatefulWidget {
  const ClawCatSticker({super.key, required this.height, this.drop});

  final double height;
  final Animation<double>? drop;

  @override
  State<ClawCatSticker> createState() => _ClawCatStickerState();
}

class _ClawCatStickerState extends State<ClawCatSticker>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 1400);
  static const _idleInterval = Duration(seconds: 4);

  AnimationController? _idle;
  Timer? _timer;
  bool _idleEnabled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIdleMode();
  }

  @override
  void didUpdateWidget(covariant ClawCatSticker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIdleMode();
  }

  void _syncIdleMode() {
    final enabled = widget.drop == null &&
        !MediaQuery.disableAnimationsOf(context) &&
        ModalRoute.isCurrentOf(context) != false;
    if (enabled == _idleEnabled) return;
    _idleEnabled = enabled;
    if (enabled) {
      final idle = _idle ??= AnimationController(
        vsync: this,
        duration: _duration,
      );
      _timer = Timer.periodic(_idleInterval, (_) {
        if (mounted && _idleEnabled) idle.forward(from: 0);
      });
    } else {
      _timer?.cancel();
      _timer = null;
      _idle
        ?..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _idle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drop = widget.drop;
    if (drop != null) {
      return AnimatedBuilder(
        animation: drop,
        builder: (_, __) => _layout(drop.value),
      );
    }
    final idle = _idle;
    if (!_idleEnabled || idle == null) return _layout(0);
    return AnimatedBuilder(
      animation: idle,
      builder: (_, __) => _layout(idle.value),
    );
  }

  Widget _layout(double value) {
    final height = widget.height;
    final width = height * 348 / (423 * 1.18);
    final clawWidth = width * 0.26;
    final clawHeight = clawWidth * 8 / 13;
    final maxTop = math.max(0.0, height * 0.62 - clawHeight / 2);
    final v = value.clamp(0.0, 1.0).toDouble();
    final top = switch (v) {
      <= 0 => 0.0,
      < 0.45 => maxTop * Curves.easeIn.transform(v / 0.45),
      <= 0.55 => maxTop,
      < 1 => maxTop * (1 - Curves.easeOut.transform((v - 0.55) / 0.45)),
      _ => 0.0,
    };
    final closed = v >= 0.45 && v < 1;
    final angle = switch (v) {
      <= 0 => 0.0,
      < 0.3 => 1.0 * Curves.easeIn.transform(v / 0.3),
      <= 0.5 => 1.0,
      < 1 => 1.0 * (1 - Curves.elasticOut.transform((v - 0.5) / 0.5)),
      _ => 0.0,
    };

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: height * 0.18,
            width: width,
            height: height * 0.82,
            child: Center(
              child: AspectRatio(
                aspectRatio: 348 / 423,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/claw/claw_cat.png',
                      filterQuality: FilterQuality.none,
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                    Transform.rotate(
                      angle: angle,
                      alignment: const Alignment(0.758, -0.03),
                      child: Image.asset(
                        'assets/claw/claw_lever.png',
                        filterQuality: FilterQuality.none,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: width / 2 - 1,
            top: 0,
            width: 2,
            height: top,
            child: CustomPaint(painter: _CablePainter()),
          ),
          Positioned(
            left: (width - clawWidth) / 2,
            top: top,
            width: clawWidth,
            height: clawHeight,
            child: CustomPaint(
              painter:
                  PixelPainter(closed ? _closedClaw : _openClaw, _clawColors),
            ),
          ),
        ],
      ),
    );
  }
}

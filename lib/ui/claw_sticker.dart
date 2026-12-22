import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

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

/// The slot-machine cat. Its arm waves like a maneki-neko: drag the paw
/// down (or tap it) to pull, then it springs back up. The belly window
/// fractions below locate the white reel screen inside the sprite so the
/// game can overlay live reels on it.
class ClawCatSticker extends StatefulWidget {
  const ClawCatSticker(
      {super.key, required this.height, this.drop, this.onPull});

  static const aspect = 348 / 423;

  /// White belly window inside the sprite, as fractions of the image.
  static const bellyLeft = 0.092;
  static const bellyTop = 0.545;
  static const bellyWidth = 0.668;
  static const bellyHeight = 0.2;

  final double height;

  /// Drives the wave during a pull (0 → 1 in ~1.4 s).
  final Animation<double>? drop;

  /// When set, the paw can be dragged or tapped to start a pull.
  final VoidCallback? onPull;

  @override
  State<ClawCatSticker> createState() => _ClawCatStickerState();
}

class _ClawCatStickerState extends State<ClawCatSticker>
    with TickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 1400);
  static const _idleInterval = Duration(seconds: 4);

  AnimationController? _idle;
  AnimationController? _spring;
  AnimationController? _bob;
  Timer? _timer;
  bool _idleEnabled = false;
  double? _drag;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIdleMode();
    _syncBob();
  }

  @override
  void didUpdateWidget(covariant ClawCatSticker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIdleMode();
  }

  void _syncBob() {
    final on = !MediaQuery.disableAnimationsOf(context) &&
        ModalRoute.isCurrentOf(context) != false;
    if (on) {
      if (_bob == null) {
        _bob = AnimationController(
            vsync: this, duration: const Duration(milliseconds: 1500))
          ..repeat(reverse: true);
      } else if (!_bob!.isAnimating) {
        _bob!.repeat(reverse: true);
      }
    } else {
      _bob?.stop();
    }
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
    _spring?.dispose();
    _bob?.dispose();
    super.dispose();
  }

  double _wave(double v) => switch (v.clamp(0.0, 1.0)) {
        <= 0 => 0.0,
        < 0.3 => Curves.easeIn.transform(v / 0.3),
        <= 0.5 => 1.0,
        < 1 => 1 - Curves.elasticOut.transform((v - 0.5) / 0.5),
        _ => 0.0,
      };

  void _dragUpdate(DragUpdateDetails d) {
    setState(() {
      _drag = ((_drag ?? 0) + d.primaryDelta! / 110).clamp(0.0, 1.0);
    });
  }

  void _dragEnd(DragEndDetails d) {
    final p = _drag ?? 0;
    if (p > 0.55) {
      setState(() => _drag = null);
      widget.onPull?.call();
    } else {
      _spring?.dispose();
      final spring = _spring = AnimationController(
          vsync: this, duration: const Duration(milliseconds: 350));
      spring.addListener(() {
        if (mounted) setState(() {});
      });
      spring.forward(from: 0).whenComplete(() {
        if (mounted) setState(() => _drag = null);
      });
    }
  }

  double _progress(double dropValue) {
    final drag = _drag;
    if (drag != null) {
      final spring = _spring;
      if (spring != null && spring.isAnimating) {
        return drag * (1 - Curves.elasticOut.transform(spring.value));
      }
      return drag;
    }
    return _wave(dropValue);
  }

  @override
  Widget build(BuildContext context) {
    final drop = widget.drop;
    final width = widget.height * ClawCatSticker.aspect;
    Widget child;
    if (drop != null) {
      child = AnimatedBuilder(
        animation: drop,
        builder: (_, __) => _layout(width, _progress(drop.value)),
      );
    } else {
      final idle = _idle;
      if (!_idleEnabled || idle == null) {
        child = _layout(width, _progress(0));
      } else {
        child = AnimatedBuilder(
          animation: idle,
          builder: (_, __) => _layout(width, _progress(idle.value)),
        );
      }
    }
    if (widget.onPull != null) {
      child = InkWell(
        onTap: () => widget.onPull!(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: child),
              // Only the lever zone claims vertical drags, so scrolling the
              // page over the rest of the cat never spends a pull.
              Positioned(
                right: 0,
                top: 0,
                width: width * 0.45,
                height: widget.height * 0.6,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: _dragUpdate,
                  onVerticalDragEnd: _dragEnd,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final bob = _bob;
    if (bob != null && bob.isAnimating) {
      child = AnimatedBuilder(
        animation: bob,
        builder: (_, c) {
          final dy = math.sin(bob.value * math.pi) * widget.height * 0.014;
          return Transform.translate(offset: Offset(0, dy), child: c);
        },
        child: child,
      );
    }
    return SizedBox(width: width, height: widget.height, child: child);
  }

  Widget _layout(double width, double pull) {
    final height = width / ClawCatSticker.aspect;
    // Front-view perspective: the paw comes toward the player — it grows and
    // swings down in front of the belly instead of rotating sideways.
    final scale = 1 + 0.45 * pull;
    final dx = -width * 0.12 * pull;
    final dy = height * 0.15 * pull;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/claw/claw_cat.png',
            filterQuality: FilterQuality.none,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
        Positioned.fill(
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(
              scale: scale,
              alignment: const Alignment(0.758, -0.03),
              child: Image.asset(
                'assets/claw/claw_lever.png',
                filterQuality: FilterQuality.none,
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

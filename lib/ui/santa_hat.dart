import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/season.dart';

export '../services/season.dart';

/// Cats whose clip is already Christmas-themed keep their own look.
bool wearsSantaHat(String catId, [DateTime? now]) =>
    isChristmasSeason(now) && !catId.startsWith('xmas_');

/// Draws a Santa hat over the top-left corner of a meme clip.
class SantaHatOverlay extends StatelessWidget {
  const SantaHatOverlay({super.key, required this.catId, required this.child});
  final String catId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!wearsSantaHat(catId)) return child;
    // No LayoutBuilder: notices measure this clip's intrinsic size.
    return Stack(clipBehavior: Clip.none, children: [
      child,
      Positioned.fill(
        child: IgnorePointer(
          child: Align(
            alignment: Alignment.topLeft,
            child: FractionallySizedBox(
              widthFactor: 0.34,
              child: FractionalTranslation(
                translation: const Offset(-0.08, -0.15),
                child: Transform.rotate(
                  angle: -0.35,
                  child: AspectRatio(
                    aspectRatio: 1.25,
                    child: CustomPaint(
                      key: const ValueKey('santa_hat'),
                      painter: _HatPainter(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

class _HatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final red = Paint()..color = const Color(0xffd62828);
    final shade = Paint()..color = const Color(0xff9d1b1b);
    final white = Paint()..color = Colors.white;
    final cone = Path()
      ..moveTo(s.width * 0.08, s.height * 0.78)
      ..quadraticBezierTo(
          s.width * 0.35, s.height * 0.05, s.width * 0.78, s.height * 0.12)
      ..quadraticBezierTo(
          s.width * 0.82, s.height * 0.45, s.width * 0.92, s.height * 0.78)
      ..close();
    canvas.drawShadow(cone, Colors.black, 3, false);
    canvas.drawPath(cone, red);
    canvas.drawPath(
        Path()
          ..moveTo(s.width * 0.55, s.height * 0.2)
          ..quadraticBezierTo(
              s.width * 0.75, s.height * 0.4, s.width * 0.88, s.height * 0.78)
          ..lineTo(s.width * 0.7, s.height * 0.78)
          ..close(),
        shade);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(0, s.height * 0.68, s.width, s.height * 0.24),
            Radius.circular(s.height * 0.12)),
        white);
    canvas.drawCircle(Offset(s.width * 0.8, s.height * 0.12),
        math.max(3, s.width * 0.11), white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

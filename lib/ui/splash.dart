import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/cats.dart';
import '../l10n.dart';
import '../services/progress.dart';
import '../services/sfx.dart';

import 'map_screen.dart';
import 'meme_player.dart';

/// Branded intro shown while the app finishes its first paint:
/// logo pulses in while the next cat videos download, then the map opens
/// by itself (a click or key skips the wait). Music starts on the first
/// click/key, the earliest moment browsers allow sound.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..forward();
    // Fetch the next cat videos now, so they play without lag later.
    final locked = Progress.instance.collectionCats
        .where((c) => !Progress.instance.unlockedCats.contains(c.id))
        .take(5);
    MemeBurst.warm([
      ...locked,
      ...kCats.where((c) => kCommonPool.contains(c.id)),
    ]);
    _auto = Timer(const Duration(milliseconds: 1800), _start);
  }

  Timer? _auto;

  bool _leaving = false;

  void _start() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Sfx.poke();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => const MapScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _auto?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e is KeyDownEvent) _start();
        return KeyEventResult.handled;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _start,
        child: Scaffold(
          backgroundColor: const Color(0xff0c282c),
          body: SafeArea(
              child: Center(
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: AnimatedBuilder(
                          animation: _c,
                          builder: (context, _) {
                            final t = MediaQuery.disableAnimationsOf(context)
                                ? 1.0
                                : _c.value;
                            final l = L.instance;
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                    l.pick('CORREO DEL POLO NORTE',
                                        'NORTH POLE POST'),
                                    style: const TextStyle(
                                        color: Color(0xffffd987),
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 3)),
                                const SizedBox(height: 14),
                                Transform.scale(
                                  scale: .98 + .02 * t,
                                  child: Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      color: const Color(0xff1d4244),
                                    ),
                                    child: AspectRatio(
                                      aspectRatio: 960 / 432,
                                      child: Image.asset(
                                          'assets/video/xmas_workshop.jpg',
                                          fit: BoxFit.cover,
                                          excludeFromSemantics: true),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  l.pick('Navidad en CodeCats',
                                      'Christmas in CodeCats'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xfffff3d6)),
                                ),
                                Text(
                                    l.pick(
                                        'Entre reto y reto, buscá los regalos y los duendes.',
                                        'Between challenges, look for hidden gifts and elves.'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xffc5dfd9))),
                                const SizedBox(height: 8),
                                Text(l.t('notebook_practice'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xffffd987))),
                                const SizedBox(height: 18),
                                SizedBox(
                                    width: 140,
                                    child: LinearProgressIndicator(
                                        value: t,
                                        minHeight: 3,
                                        color: const Color(0xffffd987))),
                              ],
                            );
                          },
                        ),
                      )))),
        ),
      ),
    );
  }
}

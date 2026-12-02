import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../data/christmas.dart';
import '../l10n.dart';
import '../services/progress.dart';

/// Only mount a decoder for the visible route. The same illustration remains
/// available if reduced motion is on or the platform cannot play H.264.
class ChristmasScene extends StatelessWidget {
  const ChristmasScene({super.key, required this.finale});
  final bool finale;

  @override
  Widget build(BuildContext context) {
    final base = 'assets/video/xmas_${finale ? 'northstar' : 'workshop'}';
    final poster =
        Image.asset('$base.jpg', fit: BoxFit.cover, excludeFromSemantics: true);
    final animate = !MediaQuery.disableAnimationsOf(context) &&
        ModalRoute.isCurrentOf(context) != false;
    return Semantics(
      image: true,
      label: finale
          ? L.instance.pick(
              'El Guardián corona el árbol con la Estrella Polar.',
              'The Guardian crowns the tree with the North Star.')
          : L.instance.pick('Luna descubre una estrella dentro de un regalo.',
              'Luna discovers a star inside a present.'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: 960 / 432,
          child: animate
              ? _Movie(key: ValueKey(base), base: base, poster: poster)
              : poster,
        ),
      ),
    );
  }
}

class _Movie extends StatefulWidget {
  const _Movie({super.key, required this.base, required this.poster});
  final String base;
  final Widget poster;
  @override
  State<_Movie> createState() => _MovieState();
}

class _MovieState extends State<_Movie> {
  late final _video = VideoPlayerController.asset('${widget.base}.mp4',
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
  bool _ready = false;
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await _video.initialize();
      if (!mounted) return;
      await _video.setVolume(0);
      if (!mounted) return;
      setState(() => _ready = true);
      await _video.play();
    } catch (_) {
      // Keep the poster if unsupported; if autoplay was blocked, offer play.
    }
  }

  @override
  void dispose() {
    _video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return widget.poster;
    return ValueListenableBuilder(
      valueListenable: _video,
      builder: (_, value, __) {
        if (value.hasError) return widget.poster;
        return Stack(fit: StackFit.expand, children: [
          VideoPlayer(_video),
          Positioned(
            bottom: 4,
            right: 4,
            child: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
              tooltip: value.isPlaying
                  ? L.instance.pick('Pausar animación', 'Pause animation')
                  : L.instance.pick('Reproducir animación', 'Play animation'),
              icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
              onPressed: () async {
                if (value.isPlaying) {
                  await _video.pause();
                } else {
                  if (value.isCompleted) await _video.seekTo(Duration.zero);
                  if (mounted) await _video.play();
                }
              },
            ),
          ),
        ]);
      },
    );
  }
}

class ChristmasLights extends StatelessWidget {
  const ChristmasLights({super.key, this.newLight});
  final String? newLight;

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: Progress.instance, builder: _buildLights);

  Widget _buildLights(BuildContext context, Widget? _) {
    final solved = {
      for (final lv in kChristmasLevels)
        if (Progress.instance.levels[lv.id]?.solved == true) lv.id
    };
    final total = kChristmasLevels.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ExcludeSemantics(
        child: Wrap(children: [
          for (final lv in kChristmasLevels)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: lv.id == newLight ? 0.0 : 1.0, end: 1.0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 850),
              builder: (_, t, __) {
                final lit = solved.contains(lv.id);
                final color = lit ? const Color(0xffffd578) : Colors.white38;
                return Transform.scale(
                    scale: 1 + .36 * math.sin(t * math.pi),
                    child: Icon(lit ? Icons.lightbulb : Icons.lightbulb_outline,
                        color:
                            color.withValues(alpha: lit ? .40 + .60 * t : .5),
                        size: 21));
              },
            )
        ]),
      ),
      Text(L.instance.pick('${solved.length} de $total luces encendidas',
          '${solved.length} of $total lights on')),
    ]);
  }
}

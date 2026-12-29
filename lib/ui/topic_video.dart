import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../data/topic_videos.dart';
import '../services/cloud.dart';
import '../l10n.dart';
import '../services/progress.dart';
import '../services/sfx.dart';
import 'theme.dart';

/// Before a level that introduces a topic with a video, offer it once.
Future<void> maybeShowTopicVideo(BuildContext context, String levelId) async {
  final v = topicVideoFor(levelId);
  if (v == null) return;
  final p = Progress.instance;
  final seenKey = 'tv_v${v.version}_$levelId';
  if (p.talkSeen(seenKey)) return;
  p.markTalkSeen(seenKey);
  final l = L.instance;
  final m = v.seconds ~/ 60, s = v.seconds % 60;
  final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
            title: Row(children: [
              const Text('🎬', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(l.pick(v.titleEs, v.titleEn),
                      style: const TextStyle(fontWeight: FontWeight.w800))),
            ]),
            content: Text(
                l.pick(
                    'Antes de empezar, el Profe preparó un video animado de $m:${s.toString().padLeft(2, '0')} que explica la idea. ¿Lo mirás?',
                    'Before you start, the Prof made a $m:${s.toString().padLeft(2, '0')} animated video explaining the idea. Watch it?'),
                style: const TextStyle(fontSize: 16, height: 1.35)),
            actions: [
              TextButton(
                  key: const ValueKey('tv-skip'),
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l.pick('Ahora no', 'Not now'))),
              FilledButton(
                  key: const ValueKey('tv-play'),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l.pick('▶ Mirar', '▶ Watch'))),
            ],
          ));
  Cloud.instance
      .log('topic_video_offer', levelId: levelId, data: {'accepted': yes});
  if (yes == true && context.mounted) {
    await watchTopicVideo(context, levelId);
  }
}

/// Opens the player; used by the offer and the 🎬 replay button.
Future<void> watchTopicVideo(BuildContext context, String levelId) async {
  final v = topicVideoFor(levelId);
  if (v == null) return;
  await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => TopicVideoScreen(levelId: levelId, video: v)));
}

bool showRotateHint(double aspectRatio, Orientation orientation) =>
    aspectRatio > 1 && orientation == Orientation.portrait;

class TopicVideoLayout extends StatelessWidget {
  const TopicVideoLayout({
    super.key,
    required this.aspectRatio,
    required this.orientation,
    required this.video,
    required this.rotateHint,
    required this.progress,
  });

  final double aspectRatio;
  final Orientation orientation;
  final Widget video;
  final Widget rotateHint;
  final Widget progress;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: video,
            ),
          ),
          if (showRotateHint(aspectRatio, orientation))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: rotateHint,
            ),
          progress,
        ],
      );
}

/// Fullscreen player; reports how much was watched.
class TopicVideoScreen extends StatefulWidget {
  const TopicVideoScreen(
      {super.key, required this.levelId, required this.video});
  final String levelId;
  final TopicVideo video;

  @override
  State<TopicVideoScreen> createState() => _TopicVideoScreenState();
}

class _TopicVideoScreenState extends State<TopicVideoScreen> {
  late final VideoPlayerController _vc;
  bool _ready = false, _failed = false, _ended = false;
  Duration _max = Duration.zero;

  @override
  void initState() {
    super.initState();
    _vc = VideoPlayerController.asset(widget.video.asset);
    Cloud.instance.log('topic_video_open', levelId: widget.levelId);
    Sfx.holdMusic();
    _vc.addListener(_tick);
    _vc.initialize().then((_) async {
      if (!mounted) return;
      await _vc.setVolume(1);
      setState(() => _ready = true);
      await _vc.play();
    }, onError: (_) {
      if (mounted) setState(() => _failed = true);
    });
  }

  void _tick() {
    final v = _vc.value;
    if (!v.isInitialized) return;
    if (v.position > _max) _max = v.position;
    if (!_ended && v.duration > Duration.zero && v.position >= v.duration) {
      _ended = true;
      Cloud.instance.log('topic_video_end', levelId: widget.levelId);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    final d = _vc.value.duration.inSeconds;
    if (_ready && d > 0) {
      Cloud.instance.log('topic_video_close', levelId: widget.levelId, data: {
        'watched_s': _max.inSeconds,
        'pct': (100 * _max.inSeconds / d).round(),
      });
    }
    _vc.removeListener(_tick);
    _vc.dispose();
    Sfx.releaseMusic();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.instance;
    final v = _vc.value;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF222222),
        title: Text('🎬 ${l.pick(widget.video.titleEs, widget.video.titleEn)}',
            style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: Center(
          child: _failed
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                      l.pick('No se pudo cargar el video.',
                          'The video could not be loaded.'),
                      style: const TextStyle(color: Colors.white70)),
                )
              : !_ready
                  ? const CircularProgressIndicator()
                  : TopicVideoLayout(
                      aspectRatio: v.aspectRatio,
                      orientation: MediaQuery.orientationOf(context),
                      video: GestureDetector(
                        onTap: () =>
                            _vc.value.isPlaying ? _vc.pause() : _vc.play(),
                        child: VideoPlayer(_vc),
                      ),
                      rotateHint: Text(
                          l.pick('📱 Girá el celular para verlo grande',
                              '📱 Rotate your phone to watch it big'),
                          style: const TextStyle(color: Colors.white70)),
                      progress: VideoProgressIndicator(_vc,
                          allowScrubbing: true,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          colors: const VideoProgressColors(
                              playedColor: AppTheme.accent)),
                    ),
        ),
      ),
    );
  }
}

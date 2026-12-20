/// Animated videos that introduce a topic, keyed by the level that first
/// needs it. Orientation may vary; narrated by the Prof's voice; animated with
/// Remotion + three.js (see `tools/video/README.md`).
class TopicVideo {
  const TopicVideo(this.asset, this.titleEs, this.titleEn, this.seconds,
      {this.version = 1});
  final String asset, titleEs, titleEn;

  /// Whole seconds; shown as m:ss on the offer card.
  final int seconds;

  /// Bump when the video is remade so it is offered once again to kids who
  /// already saw the previous cut.
  final int version;
}

const Map<String, TopicVideo> kTopicVideos = {
  'w5l6': TopicVideo('assets/video/fibonacci.mp4', 'Los gatitos de Fibonacci',
      "Fibonacci's kittens", 127,
      version: 3),
};

TopicVideo? topicVideoFor(String levelId) => kTopicVideos[levelId];

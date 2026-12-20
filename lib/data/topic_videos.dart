/// Animated videos that introduce a topic, keyed by the level that first
/// needs it. Horizontal 16:9, narrated by Jorge; made with manim under
/// `tools/video/` (voice from the `tts` function).
class TopicVideo {
  const TopicVideo(this.asset, this.titleEs, this.titleEn, this.seconds);
  final String asset, titleEs, titleEn;

  /// Whole seconds; shown as m:ss on the offer card.
  final int seconds;
}

const Map<String, TopicVideo> kTopicVideos = {
  'w5l6': TopicVideo('assets/video/fibonacci.mp4', 'La colonia de Fibonacci',
      'The Fibonacci colony', 99),
};

TopicVideo? topicVideoFor(String levelId) => kTopicVideos[levelId];

import 'dart:math' as math;

import '../data/claw.dart';

enum ClawKind { single, pair, triple, cat }

/// What one pull of the claw gave. [reels] holds three topic ids, or
/// `cat` three times.
class ClawPull {
  const ClawPull(this.kind, this.reels, this.topic, this.pieces,
      {this.cat, this.newCat = false});
  final ClawKind kind;
  final List<String> reels;
  final String topic;
  final int pieces;
  final String? cat;
  final bool newCat;
}

/// The claw machine's rules over the counters kept in `Progress.mathGym`.
/// Every counter only grows, so the cloud's max-merge keeps them safe.
class Claw {
  Claw(this.m);
  final Map<String, List<int>> m;

  static const kFreePerDay = 3;
  static const kWinPulls = 1, kNotebookPulls = 2, kLegendPulls = 3;

  /// A reel cat is certain on this pull without one; the odds start
  /// climbing at [kSoftPity].
  static const kPity = 30, kSoftPity = 20;
  static const kCatOdds = 0.03, kTripleOdds = 0.12, kPairOdds = 0.38;

  /// Pieces a golden piece is worth, and extra pulls for a repeated cat.
  static const kGolden = 3, kDupPulls = 2;

  List<int> get _n {
    final n = m['claw_n'] ??= [0, 0, 0, 0];
    while (n.length < 4) {
      n.add(0);
    }
    return n;
  }

  int get pulls => m['claw_n']?[0] ?? 0;
  int get tickets => (m['claw_n']?[1] ?? 0) - (m['claw_n']?[2] ?? 0);
  int get sinceCat => pulls - (m['claw_n']?[3] ?? 0);
  int get untilCat => math.max(1, kPity - sinceCat);

  int freeLeft(int day) {
    return math.max(0, kFreePerDay - (m['claw_d_$day']?[0] ?? 0));
  }

  int available(int day) => freeLeft(day) + tickets;

  void earn(int k) => _n[1] += k;

  int pieces(String topic) {
    final p = m['claw_p_$topic'];
    return p == null ? 0 : p[0] - p[1];
  }

  int golden(String topic) => m['claw_g_$topic']?[0] ?? 0;

  void _give(String topic, int k) => (m['claw_p_$topic'] ??= [0, 0])[0] += k;

  bool hasCat(String id) => m.containsKey('claw_c_$id');

  bool forged(ClawRecipe r) => m.containsKey('claw_r_${r.levelId}');

  static List<ClawTopic> topicsFor(int worlds) => [
        for (final t in kClawTopics)
          if (t.world <= math.max(1, worlds)) t
      ];

  static bool known(ClawRecipe r, int worlds) =>
      r.needs.keys.every((t) => clawTopic(t).world <= math.max(1, worlds));

  bool canForge(ClawRecipe r) =>
      !forged(r) && r.needs.entries.every((e) => pieces(e.key) >= e.value);

  bool forge(ClawRecipe r) {
    if (!canForge(r)) return false;
    r.needs.forEach((t, k) => m['claw_p_$t']![1] += k);
    m['claw_r_${r.levelId}'] = [1, 0];
    return true;
  }

  /// The recipe the reels lean toward: the first known one not forged.
  ClawRecipe? target(int worlds) {
    for (final r in kClawRecipes) {
      if (!forged(r) && known(r, worlds)) return r;
    }
    return null;
  }

  double catOdds() {
    final s = sinceCat + 1;
    if (s >= kPity) return 1;
    if (s <= kSoftPity) return kCatOdds;
    return kCatOdds + (1 - kCatOdds) * (s - kSoftPity) / (kPity - kSoftPity);
  }

  /// One pull, or null with none left. Always gives at least one piece;
  /// the reels show exactly what was won.
  ClawPull? pull(math.Random rnd, {required int day, required int worlds}) {
    final free = freeLeft(day);
    if (free <= 0 && tickets <= 0) return null;
    final n = _n;
    if (free > 0) {
      // One key per day: a shared key would max-merge today's date with
      // yesterday's count.
      m.removeWhere((k, _) => k.startsWith('claw_d_') && k != 'claw_d_$day');
      (m['claw_d_$day'] ??= [0, 0])[0]++;
    } else {
      n[2]++;
    }
    final topics = topicsFor(worlds);
    final goal = target(worlds);
    String pick([String? not]) {
      final pool = [
        for (final t in topics)
          if (t.id != not) t
      ];
      final w = [
        for (final t in pool)
          goal != null && pieces(t.id) < (goal.needs[t.id] ?? 0) ? 3 : 1
      ];
      var x = rnd.nextInt(w.fold(0, (a, b) => a + b));
      for (var i = 0; i < pool.length; i++) {
        if ((x -= w[i]) < 0) return pool[i].id;
      }
      return pool.last.id;
    }

    final isCat = rnd.nextDouble() < catOdds();
    n[0]++;
    final topic = pick();
    if (isCat) {
      n[3] = n[0];
      final reel = [
        for (final c in kClawCats)
          if (!c.legend) c
      ];
      final missing = [
        for (final c in reel)
          if (!hasCat(c.id)) c
      ];
      final cat = (missing.isEmpty ? reel : missing)[
          rnd.nextInt(missing.isEmpty ? reel.length : missing.length)];
      final c = m['claw_c_${cat.id}'] ??= [0, 0];
      c[0]++;
      if (missing.isEmpty) n[1] += kDupPulls;
      _give(topic, 1);
      return ClawPull(ClawKind.cat, const ['cat', 'cat', 'cat'], topic, 1,
          cat: cat.id, newCat: missing.isNotEmpty);
    }
    final r = rnd.nextDouble();
    if (r < kTripleOdds || topics.length == 1) {
      // The golden piece is completed by [keepGolden] after the question.
      _give(topic, 1);
      return ClawPull(ClawKind.triple, [topic, topic, topic], topic, 1);
    }
    final other = pick(topic);
    if (r < kTripleOdds + kPairOdds || topics.length == 2) {
      _give(topic, 2);
      final reels = [topic, topic, other]..shuffle(rnd);
      return ClawPull(ClawKind.pair, reels, topic, 2);
    }
    var third = pick(topic);
    for (var i = 0; i < 8 && third == other; i++) {
      third = pick(topic);
    }
    if (third == other) {
      third = topics.firstWhere((t) => t.id != topic && t.id != other).id;
    }
    _give(topic, 1);
    return ClawPull(ClawKind.single, [topic, other, third], topic, 1);
  }

  /// The question after three in a row: right turns the piece golden.
  void answer(String topic, bool right) {
    final q = m['claw_q'] ??= [0, 0];
    q[right ? 0 : 1]++;
    if (!right) return;
    _give(topic, kGolden - 1);
    (m['claw_g_$topic'] ??= [0, 0])[0]++;
  }
}

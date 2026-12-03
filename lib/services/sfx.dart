import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'season.dart';
import 'songs.dart';
import 'music_out_io.dart' if (dart.library.js_interop) 'music_out_web.dart';

/// Tiny synthesized sound effects & music — no audio assets needed.
/// Everything is rendered to WAV in memory: a victory arpeggio plus
/// two loopable chiptune tracks (menu: calm; battle: driving).
enum _Track {
  menu,
  battle,
  boss,
  level,
  carol,
  bossCarol,
  spooky,
  cozy,
  focus,
  exam
}

class Sfx {
  Sfx._();
  static final AudioPlayer _player = AudioPlayer();
  static final MusicOut _music = MusicOut();
  static Uint8List? _victoryWav;
  static Uint8List? _menuWav;
  static Uint8List? _battleWav;
  static Uint8List? _spookyWav;
  static Uint8List? _cozyWav;
  static Uint8List? _focusWav;
  static Uint8List? _examWav;

  static bool muted = false;
  static String _track = '';
  static bool _musicReady = false;

  static const _mutedKey = 'codecats_music_muted';
  static const _musicVolKey = 'codecats_music_volume';
  static const _memeVolKey = 'codecats_meme_volume';

  /// Music loudness (0–1), set in the sound panel.
  static double musicVolume = 0.4;

  /// Loudness of the cat meme videos (0–1).
  static double memeVolume = 1.0;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      muted = prefs.getBool(_mutedKey) ?? false;
      musicVolume = prefs.getDouble(_musicVolKey) ?? 0.4;
      memeVolume = prefs.getDouble(_memeVolKey) ?? 1.0;
      await _music.init(musicVolume);
      _musicReady = true;
    } catch (_) {}
  }

  static Future<void> setMusicVolume(double v) async {
    musicVolume = v.clamp(0.0, 1.0);
    _music.volume = musicVolume;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_musicVolKey, musicVolume);
    } catch (_) {}
  }

  static Future<void> setMemeVolume(double v) async {
    memeVolume = v.clamp(0.0, 1.0);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_memeVolKey, memeVolume);
    } catch (_) {}
  }

  static int _holds = 0;

  /// Pause the music while a cat video with sound is on screen.
  /// Calls nest: music resumes when every [holdMusic] is released.
  static void holdMusic() {
    _holds++;
    if (_holds == 1) _music.pause();
  }

  static void releaseMusic() {
    if (_holds == 0) return;
    _holds--;
    if (_holds == 0 && !muted && _track.isNotEmpty) _music.resume();
  }

  static bool _unlocked = false;

  /// Browsers block audio until the first user gesture; call this from
  /// a pointer-down listener so the queued track actually starts.
  /// The first gesture always restarts the track: a play() the browser
  /// blocked can still report "playing" while staying silent.
  static Future<void> poke() async {
    if (!_musicReady || muted || _track.isEmpty) return;
    if (_unlocked && _music.playing) return;
    _unlocked = true;
    final t = _track;
    _track = '';
    await _play(_byName(t));
  }

  static _Track _byName(String n) {
    final sep = n.indexOf(':');
    if (sep != -1) {
      final kind = n.substring(0, sep), key = n.substring(sep + 1);
      switch (kind) {
        case 'boss':
          _bossFile = key;
          return _Track.boss;
        case 'lv':
          _levelKey = key;
          return _Track.level;
        case 'bossCarol':
        case 'carol':
          _carolKey = key;
          return kind == 'carol' ? _Track.carol : _Track.bossCarol;
      }
    }
    return _Track.values
        .firstWhere((t) => t.name == n, orElse: () => _Track.menu);
  }

  /// Menu loop: Am–F–C–G at 92 bpm, soft arpeggios.
  static Future<void> menu() => _play(_Track.menu);

  /// Battle loop: Am–F–Dm–E at 132 bpm, driving bass.
  static Future<void> battle() => _play(_Track.battle);

  /// Event bosses keep their own recordings year-round; campaign bosses
  /// switch from meme songs to individual carols during Christmas.
  static Future<void> boss(String levelId) {
    final world = RegExp(r'^(w\d+)l').firstMatch(levelId)?.group(1) ??
        (levelId.startsWith('hw') ? 'hw' : levelId);
    final eventFile = const {
      'xmas5': 'boss_xmas.mp3',
      'xmas10': 'boss_xmas10.mp3',
    }[levelId];
    if (eventFile != null) {
      _bossFile = eventFile;
    } else if (isChristmasSeason(clock())) {
      _carolKey = _bossCarols[world] ?? 'taller';
      return _play(_Track.bossCarol);
    } else {
      _bossFile =
          kBossSongs.containsKey(world) ? 'boss_$world.mp3' : 'boss.mp3';
    }
    return _play(_Track.boss);
  }

  static String _bossFile = 'boss.mp3';
  static const _bossCarols = {
    'w1': 'xmas1',
    'w2': 'xmas2',
    'w3': 'adeste',
    'w4': 'xmas4',
    'w5': 'xmas6',
    'w6': 'greensleeves',
    'w7': 'hark',
    'w8': 'xmas7',
    'w9': 'xmas8',
    'w10': 'xmas9',
    'w11': 'wenceslas',
    'w12': 'emmanuel',
    'w13': 'manger',
    'w14': 'xmas3',
    'w15': 'taller',
    'hw': 'kings',
  };

  /// Level loop: each world has its base song and each level a variant
  /// of it (some worlds, like the water one, sound completely different).
  static Future<void> level(String world, int index) {
    _levelKey = '$world:${index % 4}';
    return _play(_Track.level);
  }

  static String _levelKey = 'w1:0';

  /// Christmas event: a different public-domain carol for the Taller
  /// (`taller`) and for each non-boss level ([kCarols]).
  static Future<void> carol(String key) {
    _carolKey = key;
    return _play(_Track.carol);
  }

  static String _carolKey = 'taller';
  static final _carolWavs = <String, Uint8List>{};
  static final _levelWavs = <String, Uint8List>{};

  /// World key (`w1`…`w15`, `hw`) → meme song name, for credits/tooltips.
  static const kBossSongs = {
    'w1': 'Nyan Cat',
    'w2': 'Keyboard Cat',
    'w3': 'Chipi Chipi Chapa Chapa',
    'w4': 'Never Gonna Give You Up',
    'w5': 'Maxwell the Cat',
    'w6': 'OIIA OIIA',
    'w7': 'Caramelldansen',
    'w8': 'Coffin Dance',
    'w9': 'Monkeys Spinning Monkeys',
    'w10': 'Sneaky Snitch',
    'w11': 'Gigachad',
    'w12': 'Sandstorm',
    'w13': 'Running in the 90s',
    'w14': 'Ievan Polkka',
    'w15': 'Megalovania',
    'hw': 'Spooky Scary Skeletons',
  };

  /// Halloween event loop: Dm–Bb–Gm–A at 80 bpm, eerie square arps.
  static Future<void> spooky() => _play(_Track.spooky);

  /// Gatoteca loop: C–Am–F–G at 72 bpm, soft lullaby.
  static Future<void> cozy() => _play(_Track.cozy);

  /// Contest/exam loop: Em–C–G–D at 108 bpm, steady focus.
  static Future<void> focus() => _play(_Track.focus);

  /// Exam training (Olimpiada Nacional event): calm, jazzy study loop.
  static Future<void> exam() => _play(_Track.exam);

  /// Clock for the Christmas season; tests can move it.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Key of the track that is (or would be) playing.
  @visibleForTesting
  static String get currentTrack => _track;

  /// During the Christmas season every song is a carol: menus and calm
  /// screens get fixed ones, world levels rotate through all of them and
  /// bosses have already selected their seasonal music in [boss].
  static _Track _seasonal(_Track t) {
    if (!isChristmasSeason(clock())) return t;
    switch (t) {
      case _Track.carol:
      case _Track.bossCarol:
      case _Track.boss:
        return t;
      case _Track.level:
        final keys = kCarols.keys.toList();
        _carolKey = keys[
            _levelKey.codeUnits.fold<int>(0, (a, c) => a * 31 + c) %
                keys.length];
        return _Track.carol;
      default:
        _carolKey = const {
              _Track.battle: 'xmas1',
              _Track.spooky: 'xmas7',
              _Track.cozy: 'xmas3',
              _Track.focus: 'xmas9',
              _Track.exam: 'xmas4',
            }[t] ??
            'taller';
        return _Track.carol;
    }
  }

  static Future<void> _play(_Track t) async {
    t = _seasonal(t);
    final key = switch (t) {
      _Track.boss => 'boss:$_bossFile',
      _Track.level => 'lv:$_levelKey',
      _Track.carol => 'carol:$_carolKey',
      _Track.bossCarol => 'bossCarol:$_carolKey',
      _ => t.name,
    };
    if (_track == key) return;
    _track = key;
    if (!_musicReady || muted) return;
    try {
      if (t == _Track.boss) {
        await _music.playAsset('music/$_bossFile');
        if (_holds > 0) _music.pause();
        return;
      }
      if (t == _Track.level) {
        final k = _levelKey;
        final parts = k.split(':');
        await _music.playWav(
            key,
            () => _levelWavs[k] ??=
                synthWorldSong(parts[0], int.parse(parts[1])));
        if (_holds > 0) _music.pause();
        return;
      }
      if (t == _Track.carol || t == _Track.bossCarol) {
        final k = _carolKey;
        await _music.playWav(
            key,
            () =>
                _carolWavs[key] ??= synthCarol(k, boss: t == _Track.bossCarol));
        if (_holds > 0) _music.pause();
        return;
      }
      await _music.playWav(
          t.name,
          () => switch (t) {
                _Track.menu => _menuWav ??= _synthMenu(),
                _Track.spooky => _spookyWav ??= _synthSpooky(),
                _Track.cozy => _cozyWav ??= _synthCozy(),
                _Track.focus => _focusWav ??= _synthFocus(),
                _Track.exam => _examWav ??= _synthExam(),
                _ => _battleWav ??= _synthBattle(),
              });
      if (_holds > 0) _music.pause();
    } catch (_) {}
  }

  static Future<void> toggleMute() async {
    muted = !muted;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_mutedKey, muted);
      if (muted) {
        await _music.stop();
      } else {
        final t = _track;
        _track = '';
        await _play(_byName(t));
      }
    } catch (_) {}
  }

  static Future<void> victory() async {
    try {
      _victoryWav ??= _synthVictory();
      await _player.stop();
      await _player.play(BytesSource(_victoryWav!, mimeType: 'audio/wav'));
    } catch (_) {
      // Audio is a bonus — never let it break the game.
    }
  }

  static Future<void> dispose() async {
    await _player.dispose();
    await _music.dispose();
  }

  // -------------------------------------------------------------------------
  // Synthesis
  // -------------------------------------------------------------------------

  static double _f(int midi) =>
      440.0 * math.pow(2, (midi - 69) / 12).toDouble();

  static Uint8List _synthMenu() => _synthLoop(
        bpm: 92,
        chords: const [
          [57, 60, 64], // Am
          [53, 57, 60], // F
          [60, 64, 67], // C
          [55, 59, 62], // G
        ],
        arpGain: 0.16,
        bassGain: 0.20,
        hats: false,
      );

  static Uint8List _synthBattle() => _synthLoop(
        bpm: 132,
        chords: const [
          [45, 48, 52], // Am (bajo)
          [41, 45, 48], // F
          [38, 41, 45], // Dm
          [40, 44, 47], // E
        ],
        arpGain: 0.14,
        bassGain: 0.26,
        hats: true,
      );

  static Uint8List _synthCozy() => _synthLoop(
        bpm: 72,
        chords: const [
          [60, 64, 67], // C
          [57, 60, 64], // Am
          [53, 57, 60], // F
          [55, 59, 62], // G
          [60, 64, 67], // C
          [52, 55, 59], // Em
          [53, 57, 60], // F
          [55, 59, 62], // G
        ],
        arpGain: 0.13,
        bassGain: 0.16,
        hats: false,
      );

  static Uint8List _synthExam() => _synthLoop(
        bpm: 84,
        chords: const [
          [57, 60, 64, 67], // Am7
          [50, 54, 57, 62], // Dmaj
          [55, 59, 62, 66], // Gmaj7
          [48, 52, 55, 59], // Cmaj7
          [53, 57, 60, 64], // Fmaj7
          [52, 56, 59, 62], // E7
          [57, 60, 64, 67], // Am7
          [52, 56, 59, 62], // E7
        ],
        arpGain: 0.09,
        bassGain: 0.18,
        hats: true,
      );

  static Uint8List _synthFocus() => _synthLoop(
        bpm: 108,
        chords: const [
          [52, 55, 59], // Em
          [48, 52, 55], // C
          [55, 59, 62], // G
          [50, 54, 57], // D
        ],
        arpGain: 0.12,
        bassGain: 0.22,
        hats: true,
      );

  static Uint8List _synthSpooky() => _synthLoop(
        bpm: 80,
        chords: const [
          [50, 53, 57], // Dm
          [49, 52, 55], // C#dim
          [46, 50, 53], // Bb
          [45, 49, 52], // A
          [50, 53, 57], // Dm
          [55, 58, 62], // Gm
          [44, 47, 50], // G#dim (tritone)
          [45, 49, 52], // A
        ],
        arpGain: 0.18,
        bassGain: 0.22,
        hats: false,
      );

  /// One loopable chiptune bar sequence. Each chord lasts one bar.
  static Uint8List _synthLoop({
    required double bpm,
    required List<List<int>> chords,
    required double arpGain,
    required double bassGain,
    required bool hats,
  }) {
    const sr = 22050;
    final beat = 60.0 / bpm;
    final barLen = (beat * 4 * sr).round();
    final n = barLen * chords.length;
    final samples = Float32List(n);
    final rnd = math.Random(7);

    for (var c = 0; c < chords.length; c++) {
      final chord = chords[c];
      final barStart = c * barLen;
      // --- bass: root -12 on every beat ----------------------------------
      for (var bIdx = 0; bIdx < 4; bIdx++) {
        final start = barStart + (bIdx * beat * sr).round();
        final dur = (beat * 0.85 * sr).round();
        final f = _f(chord[0] - 12);
        _tone(samples, start, dur, f, bassGain, sr, square: false);
      }
      // --- arp: chord tones +12, eighth notes ------------------------------
      for (var e = 0; e < 8; e++) {
        final start = barStart + (e * beat * 0.5 * sr).round();
        final dur = (beat * 0.4 * sr).round();
        final f = _f(chord[e % chord.length] + 12);
        _tone(samples, start, dur, f, arpGain, sr, square: true);
      }
      // --- hats: quiet noise off-beats ------------------------------------
      if (hats) {
        for (var e = 0; e < 8; e++) {
          if (e % 2 == 0) continue;
          final start = barStart + (e * beat * 0.5 * sr).round();
          final dur = (0.03 * sr).round();
          for (var i = 0; i < dur && start + i < n; i++) {
            final env = math.exp(-i / (dur * 0.25));
            samples[start + i] += (rnd.nextDouble() * 2 - 1) * env * 0.045;
          }
        }
      }
    }
    return _toWav(samples, sr);
  }

  static void _tone(
      Float32List out, int start, int dur, double freq, double gain, int sr,
      {bool square = false}) {
    for (var i = 0; i < dur && start + i < out.length; i++) {
      final t = i / sr;
      final ph = 2 * math.pi * freq * t;
      var s = math.sin(ph) + (square ? 0.18 * math.sin(ph * 2) : 0.0);
      final env = math.min(1.0, t / 0.012) * math.exp(-2.2 * t);
      out[start + i] += s * env * gain;
    }
  }

  static Uint8List _toWav(Float32List samples, int sr) {
    final n = samples.length;
    var peak = 0.001;
    for (final s in samples) {
      if (s.abs() > peak) peak = s.abs();
    }
    final pcm = ByteData(44 + n * 2);
    void wStr(int off, String v) {
      for (var i = 0; i < 4; i++) {
        pcm.setUint8(off + i, v.codeUnitAt(i));
      }
    }

    wStr(0, 'RIFF');
    pcm.setUint32(4, 36 + n * 2, Endian.little);
    wStr(8, 'WAVE');
    wStr(12, 'fmt ');
    pcm.setUint32(16, 16, Endian.little);
    pcm.setUint16(20, 1, Endian.little);
    pcm.setUint16(22, 1, Endian.little);
    pcm.setUint32(24, sr, Endian.little);
    pcm.setUint32(28, sr * 2, Endian.little);
    pcm.setUint16(32, 2, Endian.little);
    pcm.setUint16(34, 16, Endian.little);
    wStr(36, 'data');
    pcm.setUint32(40, n * 2, Endian.little);
    for (var i = 0; i < n; i++) {
      pcm.setInt16(
          44 + i * 2, (samples[i] / peak * 30000).round(), Endian.little);
    }
    return pcm.buffer.asUint8List();
  }

  /// 16-bit PCM mono WAV: C5-E5-G5-C6 arpeggio + sparkle tail.
  static Uint8List _synthVictory() {
    const sr = 22050;
    // [freq, startSec, durSec]
    const notes = [
      [523.25, 0.00, 0.16],
      [659.25, 0.14, 0.16],
      [783.99, 0.28, 0.16],
      [1046.50, 0.42, 0.34],
      [1567.98, 0.60, 0.30], // G6 sparkle
    ];
    const total = 0.95;
    final n = (sr * total).round();
    final samples = Float32List(n);
    // [freq, startSec, durSec]
    for (final nt in notes) {
      final f = nt[0], start = (nt[1] * sr).round(), dur = (nt[2] * sr).round();
      for (var i = 0; i < dur && start + i < n; i++) {
        final t = i / sr;
        // sine + soft 3rd harmonic for a brighter chime
        var s = math.sin(2 * math.pi * f * t) +
            0.25 * math.sin(2 * math.pi * f * 3 * t);
        // attack/decay envelope
        final env =
            math.min(1.0, t / 0.015) * math.exp(-3.0 * t / (nt[2] + 0.001));
        samples[start + i] += (s * env * 0.5).toDouble();
      }
    }
    return _toWav(samples, sr);
  }
}

import 'package:flutter/material.dart';

import 'mode_intro.dart';
import '../data/phases.dart';
import 'phase_exam.dart';
import 'math_gym_screen.dart';
import 'memory_screen.dart';
import 'atcoder_screen.dart';
import 'cspj_screen.dart';
import 'ioi_screen.dart';
import 'olympiad_screens.dart';
import '../data/olympiad_tracks.dart';

import '../data/catalog.dart';
import '../data/worlds.dart';
import '../l10n.dart';
import '../models.dart';
import '../services/cloud.dart';
import '../services/progress.dart';
import '../services/tweaks.dart';
import '../services/songs.dart';
import 'account_screen.dart';
import 'admin_screen.dart';
import '../services/sfx.dart';
import 'coin.dart';
import 'collection.dart';
import 'contest.dart';
import 'dashboard.dart';
import 'departamental_screen.dart';
import 'christmas_screen.dart';
import 'claw_screen.dart';
import 'claw_sticker.dart';
import 'christmas_hunt.dart';
import 'golden_card.dart';
import 'hat_celebration.dart';
import 'keyboard_scroll.dart';
import 'level_screen.dart';
import 'profiles.dart';
import 'sound_panel.dart';
import 'review_screen.dart';
import 'notebook_notice.dart';
import 'bonus_variant.dart';
import 'coach_screen.dart';
import '../data/coach_problems.dart';
import 'trace_screen.dart';
import '../data/challenges.dart';
import 'meme_player.dart';
import 'professor.dart';
import '../data/cats.dart';
import 'theme.dart';
import 'widgets.dart';
import 'badge_shop.dart';
import 'recall_screen.dart';
import 'departamental_talk.dart';
import '../data/badges.dart';
import 'dart:async';

/// World map: the campaign path. Linear unlock — each level opens
/// when the previous one is solved.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _scroll = ScrollController();
  Timer? _badgeTick;
  bool _badgePopup = false;
  final _offeredCats = <(String?, String)>{};

  bool _alreadyOffered(CatMeme cat) =>
      _offeredCats.contains((Progress.instance.active?.id, cat.id));

  void _openNotebook() {
    final p = Progress.instance;
    if (!p.talkSeen(NotebookNotice.id)) p.markTalkSeen(NotebookNotice.id);
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
  }

  Future<void> _offerCats(List<CatMeme> cats,
      {String? captionEs, String? captionEn}) async {
    if (_badgePopup || cats.isEmpty) return;
    _badgePopup = true;
    final profile = Progress.instance.active?.id;
    _offeredCats.addAll(cats.map((c) => (profile, c.id)));
    try {
      await showCatNotices(context,
          cats: cats, captionEs: captionEs, captionEn: captionEn);
    } finally {
      _badgePopup = false;
      if (mounted) setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    Progress.instance.scheduleOldRedos();
    // Goal badges pop up as soon as the player is back on the map.
    _badgeTick = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (_badgePopup || !mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      if (await _earlyBird()) return;
      if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
      final topUp = Progress.instance.claimNotebookTopUp();
      if (topUp > 0) {
        _badgePopup = true;
        final l = L.instance;
        await HatCelebration.show(context,
            hats: topUp,
            title: l.pick('¡+$topUp gorritos por el cuaderno de errores!',
                '+$topUp caps from the error notebook!'),
            subtitle: l.pick(
                'Completamos tus premios anteriores: ahora cada uno vale ${Progress.kNotebookBonusHats} gorritos extra.',
                'We topped up your past rewards: each is now worth ${Progress.kNotebookBonusHats} extra caps.'));
        _badgePopup = false;
        return;
      }
      final unshown = Progress.instance.takeUnshownHats();
      if (unshown > 0) {
        _badgePopup = true;
        final l = L.instance;
        await HatCelebration.show(context,
            coins: Progress.kHatCoins * unshown,
            total: Progress.instance.hats,
            title: l.pick('¡+$unshown gorritos!', '+$unshown caps!'),
            subtitle: l.pick(
                'Te llegaron gorritos nuevos. Llevás ${Progress.instance.hats} 🧢',
                'New caps arrived. ${Progress.instance.hats} 🧢 so far'));
        _badgePopup = false;
        return;
      }
      final p = Progress.instance;
      if (p.active != null && !p.talkSeen(NotebookNotice.id)) {
        final profile = p.active!.id;
        _badgePopup = true;
        try {
          final open = await NotebookNotice.show(context);
          if (!mounted || p.active?.id != profile) return;
          if (open == true) {
            _openNotebook();
          } else {
            p.markTalkSeen(NotebookNotice.id);
          }
        } finally {
          _badgePopup = false;
        }
        return;
      }
      if (Progress.warm) {
        _badgePopup = true;
        final shown = await claimSleighPrize(context) ||
            (mounted && await claimGoldenPrize(context));
        _badgePopup = false;
        if (shown) return;
      }
      if (!mounted) return;
      if (Progress.warm &&
          !_talkQueued &&
          DepartamentalTalk.relevant &&
          !Progress.instance.talkSeen(DepartamentalTalk.id)) {
        setState(() {});
      }
      if (Progress.warm && Progress.instance.blitzMin >= Progress.kBlitzEvery) {
        await maybeRunBlitz(context);
        return;
      }
      p.checkCoinCats();
      p.checkCatUnlocks(milestonesOnly: true);
      final freshCats =
          p.pendingCatNotices.where((c) => !_alreadyOffered(c)).toList();
      if (freshCats.isNotEmpty) {
        await _offerCats(freshCats);
        return;
      }
      final fresh = checkGoalBadges(Progress.instance);
      if (fresh.isEmpty) return;
      _badgePopup = true;
      await showNewBadges(context, fresh);
      _badgePopup = false;
    });
  }

  /// Early-bird prize: claims it if he came back in time, or (on some
  /// days) promises one for tomorrow. True when a popup was shown.
  Future<bool> _earlyBird() async {
    final p = Progress.instance;
    final l = L.instance;
    final now = DateTime.now();
    final prize = p.claimEarly(now);
    if (prize != null) {
      Cloud.instance.log('early_bird', data: {'result': prize});
    }
    if (prize == 'cat') {
      await _offerCats(
        [kCats.firstWhere((c) => c.id == Progress.kEarlyCat)],
        captionEs:
            '🌅 ¡Llegaste temprano! Gato Madrugador, solo para madrugadores',
        captionEn: '🌅 You came early! Early Bird Cat, only for early birds',
      );
      return true;
    }
    if (prize == 'hats' || prize == 'coins' || prize == 'badge') {
      final badge = kShopBadges
          .where((b) => prize == 'badge' && b.id == p.earlyPrizeBadge)
          .firstOrNull;
      final msg = switch (prize) {
        'coins' => l.pick(
            'Premio madrugador: +${Progress.kEarlyCoins} Miaudólares.',
            'Early-bird prize: +${Progress.kEarlyCoins} Meowdollars.'),
        'badge' => l.pick(
            'Premio madrugador: la insignia «${badge?.nameEs ?? ''}», gratis. Ya es tuya: podés ponértela desde las insignias.',
            'Early-bird prize: the «${badge?.nameEn ?? ''}» badge, free. It is yours: wear it from the badges.'),
        _ => l.pick(
            'Premio madrugador: +${Progress.kEarlyHats} Gorritos Gatunos y +${Progress.kHatCoins * Progress.kEarlyHats} Miaudólares.',
            'Early-bird prize: +${Progress.kEarlyHats} Cat caps and +${Progress.kHatCoins * Progress.kEarlyHats} Meowdollars.'),
      };
      _badgePopup = true;
      if (prize == 'hats') p.markHatsShown(Progress.kEarlyHats);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.pick('🌅 ¡Llegaste temprano!', '🌅 You came early!')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            if (badge != null)
              BadgeArt(badge, size: 120)
            else
              Text(prize == 'coins' ? '🪙' * 5 : '🧢' * Progress.kEarlyHats,
                  style: const TextStyle(fontSize: 46)),
            const SizedBox(height: 8),
            Text(msg,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17)),
          ]),
          actions: [
            FilledButton(
                autofocus: true,
                onPressed: () => Navigator.pop(ctx),
                child: Text(l.pick('¡Genial!', 'Great!'))),
          ],
        ),
      );
      _badgePopup = false;
      return true;
    }
    if (!Progress.warm) return false;
    final ymd = now.year * 10000 + now.month * 100 + now.day;
    final scheduled = [
      for (final t in Tweaks.instance.applied)
        if (earlyOnDeadline('${t['topic']}', '${t['action']}') case final d?)
          if (d.isAfter(now)) d
    ]..sort();
    final adminToday = Tweaks.instance.applied.where((t) =>
        '${t['action']}'.startsWith('early_today') && t['topic'] == 'day:$ymd');
    final until = adminToday
        .map((t) => earlyTodayUntil('${t['action']}', now))
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    if (!(scheduled.isNotEmpty
        ? p.offerEarlyOn(now, scheduled.first)
        : adminToday.isNotEmpty
            ? p.offerEarlyToday(now, until: until)
            : p.offerEarly(now))) {
      return false;
    }
    final dl = p.earlyDeadlineAt!;
    final today = p.earlyIsToday;
    final fr = p.earlyFromAt;
    final win = fr != null && fr.isAfter(now)
        ? l.pick('entre las ${_hm(fr)} y las ${_hm(dl)}',
            'between ${_hm(fr)} and ${_hm(dl)}')
        : l.pick('antes de las ${_hm(dl)}', 'before ${_hm(dl)}');
    Cloud.instance.log('early_offer', data: {'deadline': dl.toIso8601String()});
    _badgePopup = true;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: SizedBox(
          width: 480,
          child: IntrinsicHeight(
              child: ProfessorSays(
            text: today
                ? l.pick(
                    '🌅 ¡Premio madrugador de hoy! Si ganás un nivel $win, te llevás un premio sorpresa, distinto cada vez. ¿Te animás?',
                    '🌅 Today\'s early-bird prize! Win a level $win and get a surprise prize, different every time. Deal?')
                : l.pick(
                    '🌅 ¡Premio madrugador! Si mañana entrás antes de las ${_hm(dl)}, te espera un premio sorpresa, distinto cada vez. ¿Te animás?',
                    '🌅 Early-bird prize! Come back tomorrow before ${_hm(dl)} and a surprise prize awaits, different every time. Deal?'),
            footer: Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                  autofocus: true,
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l.pick('¡Trato hecho!', 'Deal!'))),
            ),
          )),
        ),
      ),
    );
    _badgePopup = false;
    return true;
  }

  static String _hm(DateTime d) =>
      '${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  bool _talkQueued = false;
  bool _missionsOpen = false;

  /// Shows only the first few mission rows; the rest fold behind a
  /// toggle so the map (the game) stays in view.
  List<Widget> _fold(List<Widget> rows) {
    const keep = 6; // 3 rows, each with its spacer
    if (rows.length <= keep + 2) return rows;
    final l = L.instance;
    final hidden = (rows.length - keep) ~/ 2;
    return [
      ...rows.take(keep),
      if (_missionsOpen) ...rows.skip(keep),
      const SizedBox(height: 4),
      Tooltip(
        message: _missionsOpen
            ? l.pick('Esconder la lista', 'Hide the list')
            : l.pick('Ver todas las actividades', 'See all activities'),
        child: TextButton.icon(
          onPressed: () => setState(() => _missionsOpen = !_missionsOpen),
          icon: Icon(_missionsOpen ? Icons.expand_less : Icons.expand_more),
          label: Text(_missionsOpen
              ? l.pick('Ver menos', 'Show less')
              : l.pick('Ver $hidden más', 'Show $hidden more')),
        ),
      ),
    ];
  }

  @override
  void dispose() {
    _badgeTick?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.instance;
    final progress = Progress.instance;
    final ids = orderedLevelIds(kWorlds);
    // Phones in portrait: the row of icons does not fit, so everything
    // but coins/profile/event goes into one menu.
    final narrow = MediaQuery.sizeOf(context).width < 760;

    return AnimatedBuilder(
      animation:
          Listenable.merge([progress, Cloud.instance, CoachStore.instance]),
      builder: (context, _) {
        if (progress.blitzMin >= Progress.kBlitzEvery) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
              maybeRunBlitz(context);
            }
          });
        }
        if (Progress.warm &&
            DepartamentalTalk.relevant &&
            !progress.talkSeen(DepartamentalTalk.id) &&
            !_talkQueued) {
          _talkQueued = true;
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted &&
                (ModalRoute.of(context)?.isCurrent ?? false) &&
                !progress.talkSeen(DepartamentalTalk.id)) {
              DepartamentalTalk.show(context);
            } else {
              _talkQueued = false;
            }
          });
        }
        const stickerHeight = 128.0;
        return Scaffold(
          floatingActionButton: Semantics(
            button: true,
            label: l.pick('La garra de Miaurício', "Miaurício's claw"),
            child: Tooltip(
              message: l.pick('La garra de Miaurício', "Miaurício's claw"),
              child: GestureDetector(
                key: const ValueKey('claw-sticker'),
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ClawScreen()));
                  if (mounted) setState(() {});
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const ClawCatSticker(height: stickerHeight),
                    if (progress.clawPullsLeft > 0)
                      Positioned(
                        top: stickerHeight * 0.18 - 6,
                        right: -6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF4D6D),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Text(
                            '${progress.clawPullsLeft}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.t('app_title'),
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                if (MediaQuery.sizeOf(context).width >= 600)
                  Text(l.t('subtitle'),
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textLo)),
              ],
            ),
            actions: [
              const StarBadge(),
              const CoinBadge(),
              _profileChip(),
              if (narrow)
                _moreMenu(l)
              else ...[
                IconButton(
                  tooltip: l.t('tip_contest'),
                  icon: const Icon(Icons.emoji_events_outlined),
                  onPressed: _openContest,
                ),
                IconButton(
                  tooltip: l.t('tip_collection'),
                  icon: const Icon(Icons.catching_pokemon),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CollectionScreen()),
                  ),
                ),
                IconButton(
                  tooltip: l.pick('Tienda de insignias', 'Badge shop'),
                  icon: const Icon(Icons.storefront_outlined),
                  onPressed: _openShop,
                ),
                IconButton(
                  tooltip: l.t('tip_practice'),
                  icon: const Icon(Icons.fitness_center),
                  onPressed: _openPractice,
                ),
                _moreMenu(l, games: true),
                if (CoachStore.instance.problems.isNotEmpty)
                  IconButton(
                    tooltip:
                        l.pick('Problemas del entrenador', 'Coach problems'),
                    icon: const Icon(Icons.assignment_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CoachScreen()),
                    ),
                  ),
                IconButton(
                  tooltip: l.t('tip_notebook'),
                  icon: Badge(
                    isLabelVisible: Progress.instance.bonusLevelId != null ||
                        Progress.instance.unsolvedFails.isNotEmpty,
                    label: Text(
                        '${Progress.instance.unsolvedFails.length + (Progress.instance.bonusLevelId == null ? 0 : 1)}'),
                    child: const Icon(Icons.menu_book_outlined),
                  ),
                  onPressed: _openNotebook,
                ),
                IconButton(
                  tooltip: l.t('tip_dashboard'),
                  icon: const Icon(Icons.leaderboard_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  ),
                ),
                if (Cloud.configured)
                  IconButton(
                    tooltip: l.t('tip_account'),
                    icon: Icon(Cloud.instance.signedIn
                        ? Icons.cloud_done_outlined
                        : Icons.account_circle_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AccountScreen()),
                    ),
                  ),
                if (Cloud.instance.isAdmin)
                  IconButton(
                    tooltip: l.t('tip_admin'),
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminScreen()),
                    ),
                  ),
                IconButton(
                  tooltip: l.t('tip_music'),
                  icon: Icon(Sfx.muted
                      ? Icons.music_off_outlined
                      : Icons.music_note_outlined),
                  onPressed: _soundPanel,
                ),
                _langButton(),
              ],
            ],
          ),
          body: KeyboardScroll(
            controller: _scroll,
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 150),
              children: [
                NotebookNotice(onOpen: _openNotebook),
                if (progress.pendingCatNotices.any(_alreadyOffered))
                  TextButton.icon(
                    onPressed: () => _offerCats(progress.pendingCatNotices),
                    icon: const Icon(Icons.pets),
                    label: Text(
                        l.pick('Ver gatos pendientes', 'See pending cats')),
                  ),
                _christmasBanner(),
                _clawBanner(),
                if (MediaQuery.sizeOf(context).shortestSide < 600) _phoneCard(),
                _departamentalBanner(),
                RankXpBar(),
                const SizedBox(height: 6),
                _missionsCard(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    '${l.t('solved')}: ${progress.solvedCount} ${l.t('progress_of')} ${ids.length}   •   '
                    '${l.t('stars')}: ${progress.totalStars}',
                    style:
                        const TextStyle(color: AppTheme.textLo, fontSize: 12),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(l.t('onboarding_tip'),
                      style: const TextStyle(
                          color: AppTheme.textLo,
                          fontSize: 12,
                          fontStyle: FontStyle.italic)),
                ),
                for (final ph in kPhases) ...[
                  _phaseHeader(ph),
                  if (ph == kPhases.first)
                    const HiddenChristmasFind(ChristmasFind.map),
                  for (final w in ph.worlds) _worldSection(w),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Spaced repetition: drop the player into a random level they
  /// already solved so the concept sticks. No XP farming — replays
  /// award 0 XP by design in [Progress.recordSolve].
  void _openPractice() {
    final l = L.instance;
    final progress = Progress.instance;
    final solved = [
      for (final lv in allLevels)
        if (progress.of(lv.id).solved) lv,
    ];
    if (solved.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.t('practice_none'))),
      );
      return;
    }
    final pick = solved[DateTime.now().millisecondsSinceEpoch % solved.length];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('💪 ${l.t('practice')}: '
              '${l.pick(pick.titleEs, pick.titleEn)}')),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LevelScreen(level: pick)),
    );
  }

  /// Today's training missions: day streak + daily
  /// challenge + adaptive recommendation + pending count.
  Widget _missionsCard() {
    final l = L.instance;
    final p = Progress.instance;
    final daily = dailyChallengeLevel();
    final rec = recommendedLevel();
    final pending = p.pendingIds;
    final bonusId = p.bonusLevelId;
    final bonus = bonusId == null ? null : levelById(bonusId);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.cardEdge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🔥 ${p.liveDayStreak} ${l.t('streak_days')}',
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          if (Progress.instance.earlyDeadlineAt != null) ...[
            const SizedBox(height: 8),
            _EarlyCountdown(Progress.instance.earlyDeadlineAt!),
          ],
          ..._fold([
            if (daily != null) ...[
              const SizedBox(height: 10),
              _missionRow(
                '🎯 ${l.t('daily_challenge')}',
                l.pick(daily.titleEs, daily.titleEn),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LevelScreen(level: daily)),
                ),
              ),
            ],
            if (rec != null) ...[
              const SizedBox(height: 6),
              _missionRow(
                '👉 ${l.t('recommended')}',
                l.pick(rec.titleEs, rec.titleEn),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LevelScreen(level: rec)),
                ),
              ),
            ],
            if (CoachStore.instance.problems
                .any((c) => !p.of(c.levelId).solved)) ...[
              const SizedBox(height: 6),
              _missionRow(
                '🧑‍🏫 ${l.pick('Del entrenador', 'From your coach')}',
                '${CoachStore.instance.problems.where((c) => !p.of(c.levelId).solved).length} ${l.pick('problemas nuevos', 'new problems')}',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoachScreen()),
                ),
              ),
            ],
            if (traceExercisesFor(p).any((t) => !p.of(t.levelId).solved)) ...[
              const SizedBox(height: 6),
              _missionRow(
                '🧠 ${l.pick('Sé la computadora', 'Be the computer')}',
                '${traceExercisesFor(p).where((t) => !p.of(t.levelId).solved).length} ${l.pick('tablas para completar', 'tables to fill')}',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ModeIntro(
                          id: 'trace', child: TraceListScreen())),
                ),
              ),
            ],
            for (final w in openClosings(p))
              if (kClosing.any((c) => c.$1 == w && !p.of(c.$3.id).solved)) ...[
                const SizedBox(height: 6),
                _missionRow(
                  '🏁 ${l.pick('Cierre del Mundo $w', 'World $w closing')}',
                  '${kClosing.where((c) => c.$1 == w && !p.of(c.$3.id).solved).length} ${l.pick('problemas: parecidos, combinados y de olimpiada', 'problems: look-alikes, combined and olympiad')}',
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ClosingScreen(world: w)),
                  ),
                ),
              ],
            const SizedBox(height: 6),
            _missionRow(
              '🐾 ${l.pick('El Camino del Bigote', 'The Whisker Path')}',
              l.pick('18 paradas para volverte campeón',
                  '18 stops to become a champion'),
              () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const ModeIntro(id: 'cspj', child: CspjScreen())),
              ),
            ),
            const SizedBox(height: 6),
            _missionRow(
              '🏅 ${l.pick('Problemas de olimpiada', 'Olympiad problems')}',
              l.pick('problemas oficiales, de a una subtarea por vez',
                  'official problems, one subtask at a time'),
              () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const ModeIntro(id: 'ioi', child: IoiScreen())),
              ),
            ),
            const SizedBox(height: 6),
            _missionRow(
              '⚡ ${l.pick('Memoria rápida', 'Quick recall')}',
              l.pick('lecciones cortas: contar casos, potencias de 2 y más',
                  'short lessons: counting, powers of 2 and more'),
              () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ModeIntro(
                        id: 'memory', child: MemoryGymScreen())),
              ),
            ),
            const SizedBox(height: 6),
            _missionRow(
              '✍️ ${l.pick('Escribir de memoria', 'Write from memory')}',
              l.pick('mirá un pedacito de código y escribilo sin mirar',
                  'look at a piece of code, then write it without looking'),
              () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const ModeIntro(id: 'recall', child: RecallScreen())),
              ),
            ),
            if (mathTopicsFor(p).isNotEmpty) ...[
              const SizedBox(height: 6),
              _missionRow(
                '🧮 ${l.pick('Gimnasio de matemática', 'Math gym')}',
                l.pick('conteo, %, divisibilidad y más para olimpiada',
                    'counting, %, divisibility and more for olympiads'),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ModeIntro(
                          id: 'mathgym', child: MathGymScreen())),
                ),
              ),
            ],
            if (coderTasksFor(p).any((t) => !p.of(t.levelId).solved)) ...[
              const SizedBox(height: 6),
              _missionRow(
                '🛠️ ${l.pick('Ronda Coder', 'Coder round')}',
                '${coderTasksFor(p).where((t) => !p.of(t.levelId).solved).length} ${l.pick('para arreglar, completar o romper', 'to fix, complete or break')}',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ModeIntro(
                          id: 'coder', child: CoderListScreen())),
                ),
              ),
            ],
            if (bonus != null) ...[
              const SizedBox(height: 6),
              Tooltip(
                message: l.t('tip_bonus'),
                child: _missionRow(
                  '🏆 ${l.t('bonus_level')}',
                  l.pick(bonus.titleEs, bonus.titleEn),
                  () => Navigator.push(
                    context,
                    bonusRoute(bonus),
                  ),
                ),
              ),
            ] else if (p.unsolvedFails.isNotEmpty) ...[
              const SizedBox(height: 6),
              _missionRow(
                '📓 ${l.t('notebook')}',
                '${p.unsolvedFails.length} ${l.pick('para volver a intentar', 'to try again')}',
                _openNotebook,
              ),
            ],
            if (pending.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                  '⚠️ ${pending.length} ${l.t('pending')} — ${l.t('pending_tip')}',
                  style: const TextStyle(color: AppTheme.bad, fontSize: 11)),
            ],
          ]),
        ],
      ),
    );
  }

  /// On phones, start with what works by touch: drag-and-drop and buttons,
  /// no typing.
  Widget _phoneCard() {
    final l = L.instance;
    final p = Progress.instance;
    final block = allLevels
        .where((lv) => lv.mode == EditorMode.blocks && !p.of(lv.id).solved);
    Widget big(String emoji, String title, String sub, String tip,
            VoidCallback onTap) =>
        Tooltip(
          message: tip,
          child: Card(
            margin: const EdgeInsets.only(top: 8),
            color: AppTheme.bg,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                child: Row(children: [
                  Text(emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800)),
                        Text(sub,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textLo)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.accent2),
                ]),
              ),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.accent2, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.pick('📱 Para jugar con el dedo', '📱 Play with your finger'),
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text(
              l.pick('Arrastrá, soltá y tocá botones: sin teclado.',
                  'Drag, drop and tap: no keyboard.'),
              style: const TextStyle(fontSize: 12, color: AppTheme.textLo)),
          if (block.isNotEmpty)
            big(
                '🧩',
                l.pick('Nivel con bloques', 'Blocks level'),
                l.pick(block.first.titleEs, block.first.titleEn),
                l.pick('Armá el programa arrastrando bloques',
                    'Build the program by dragging blocks'),
                () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => LevelScreen(level: block.first)))),
          big(
              '⚡',
              l.pick('Memoria rápida', 'Quick recall'),
              l.pick('arrastrá las fichas al lugar del código',
                  'drag the tiles into the code'),
              l.pick('Arrastrar y soltar fichas de código',
                  'Drag and drop code tiles'),
              () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ModeIntro(
                          id: 'memory', child: MemoryGymScreen())))),
          if (mathTopicsFor(p).isNotEmpty)
            big(
                '🧮',
                l.pick('Gimnasio de matemática', 'Math gym'),
                l.pick(
                    'elegí o arrastrá la respuesta', 'pick or drag the answer'),
                l.pick('Problemas de olimpiada con botones',
                    'Olympiad problems with buttons'),
                () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ModeIntro(
                            id: 'mathgym', child: MathGymScreen())))),
        ],
      ),
    );
  }

  Widget _missionRow(String label, String title, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: '$label  ',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700),
                  children: [
                    TextSpan(
                      text: title,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.accent2),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.chevron_right, size: 16, color: AppTheme.textLo),
          ],
        ),
      ),
    );
  }

  void _openContest() {
    final l = L.instance;
    if (!Progress.instance.contestActive && !canStartContest()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.t('contest_need'))),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContestScreen.openOrResume()),
    );
  }

  void _openChristmas() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChristmasScreen()),
    );
  }

  void _openDepartamental() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DepartamentalScreen()),
    );
  }

  Widget _departamentalBanner() {
    final l = L.instance;
    const blue = Color(0xFF4FB3E8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tooltip(
        message: l.pick(
            'Entrenamiento para la Olimpiada Nacional de la OBI, en marzo',
            'Training for the OBI National round, in March'),
        child: Material(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF13273A),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _openDepartamental,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: blue, width: 1.5),
              ),
              child: Row(
                children: [
                  const Text('📝', style: TextStyle(fontSize: 34)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            l.pick('Evento: Olimpiada Nacional (marzo)',
                                'Event: National Olympiad (March)'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: blue)),
                        Text(
                            l.pick(
                                'Tutorial de CMS, grader, problemas oficiales y simulacros',
                                'CMS tutorial, grader, official problems and mock exams'),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: blue),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _clawBanner() {
    final l = L.instance;
    final left = Progress.instance.clawPullsLeft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: const Color(0xFF2B1A4F),
        shape: const Border.fromBorderSide(
            BorderSide(color: Color(0xFFFFD86B), width: 2)),
        child: ListTile(
          key: const ValueKey('claw-banner'),
          leading: const Text('🕹️', style: TextStyle(fontSize: 28)),
          title: Text(l.pick('La garra de Miaurício', "Miaurício's claw"),
              style: const TextStyle(
                  fontFamily: 'monospace', fontWeight: FontWeight.w900)),
          subtitle: Text(left > 0
              ? l.pick(
                  'Tenés $left ${left == 1 ? 'tirada' : 'tiradas'}: ganá piezas de código y gatitos 8 bits',
                  'You have $left ${left == 1 ? 'pull' : 'pulls'}: win code pieces and 8-bit kittens')
              : l.pick('Ganá un nivel nuevo para conseguir otra tirada',
                  'Win a new level to earn another pull')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ClawScreen())),
        ),
      ),
    );
  }

  Widget _christmasBanner() {
    final l = L.instance;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tooltip(
        message:
            l.pick('Abrir el Taller de Navidad', 'Open the Christmas Workshop'),
        child: Material(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xff18423a),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _openChristmas,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber, width: 1.5),
                image: const DecorationImage(
                  image: AssetImage('assets/video/xmas_workshop.jpg'),
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  colorFilter:
                      ColorFilter.mode(Color(0xbd092624), BlendMode.darken),
                ),
              ),
              child: Row(
                children: [
                  const Text('🎄', style: TextStyle(fontSize: 34)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.pick('Taller de Navidad', 'Christmas Workshop'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: Colors.amber)),
                        Text(
                            l.pick(
                                'Diez retos de C++ y dos jefes hasta el Polo',
                                'Ten C++ challenges and two bosses on the road to the Pole'),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(
                            '${l.pick('Regalos y duendes escondidos', 'Hidden gifts and elves')} · ${christmasFindCount(Progress.instance)}',
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xffffdfa2))),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.amber),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _soundPanel() async {
    await showSoundPanel(context);
    if (mounted) setState(() {});
  }

  /// Everything the wide app bar shows as icons, as one menu for phones.
  /// With [games], only the mini-games and practice modes (wide screens
  /// show the rest as icons).
  Widget _moreMenu(L l, {bool games = false}) {
    final p = Progress.instance;
    final due = p.unsolvedFails.length + (p.bonusLevelId == null ? 0 : 1);
    PopupMenuItem<String> item(String v, IconData i, String text) =>
        PopupMenuItem(
          value: v,
          child: Row(children: [
            Icon(i, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ]),
        );
    return PopupMenuButton<String>(
      tooltip: games
          ? l.pick('Minijuegos y prácticas', 'Mini-games and practice')
          : l.pick('Más opciones', 'More options'),
      icon: games
          ? const Icon(Icons.sports_esports_outlined)
          : Badge(
              isLabelVisible: due > 0,
              label: Text('$due'),
              child: const Icon(Icons.menu),
            ),
      onSelected: (v) {
        switch (v) {
          case 'contest':
            _openContest();
          case 'collection':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CollectionScreen()));
          case 'practice':
            _openPractice();
          case 'shop':
            _openShop();
          case 'coach':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CoachScreen()));
          case 'trace':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ModeIntro(
                        id: 'trace', child: TraceListScreen())));
          case 'atcoder':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ModeIntro(
                        id: 'atcoder', child: AtcoderScreen())));
          case 'cspj':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const ModeIntro(id: 'cspj', child: CspjScreen())));
          case 'ioi':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const ModeIntro(id: 'ioi', child: IoiScreen())));
          case 'recall':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const ModeIntro(id: 'recall', child: RecallScreen())));
          case 'memory':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ModeIntro(
                        id: 'memory', child: MemoryGymScreen())));
          case 'math':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ModeIntro(
                        id: 'mathgym', child: MathGymScreen())));
          case 'coder':
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ModeIntro(
                        id: 'coder', child: CoderListScreen())));
          case 'notebook':
            _openNotebook();
          case 'dashboard':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()));
          case 'account':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AccountScreen()));
          case 'admin':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AdminScreen()));
          case 'sound':
            _soundPanel();
          case 'lang':
            l.setLang(l.isEs ? 'en' : 'es');
        }
      },
      itemBuilder: (c) => [
        for (final e in [
          item('contest', Icons.emoji_events_outlined, l.t('tip_contest')),
          item('collection', Icons.catching_pokemon, l.t('tip_collection')),
          item('shop', Icons.storefront_outlined,
              l.pick('Tienda de insignias', 'Badge shop')),
          item('practice', Icons.fitness_center, l.t('tip_practice')),
          if (CoachStore.instance.problems.isNotEmpty)
            item('coach', Icons.assignment_outlined,
                l.pick('Problemas del entrenador', 'Coach problems')),
          item('trace', Icons.table_chart_outlined,
              l.pick('Sé la computadora', 'Be the computer')),
          item('cspj', Icons.route_outlined,
              l.pick('El Camino del Bigote', 'The Whisker Path')),
          item('atcoder', Icons.public,
              l.pick('Problemas reales de AtCoder', 'Real AtCoder problems')),
          item('ioi', Icons.military_tech_outlined,
              l.pick('Problemas de olimpiada', 'Olympiad problems')),
          item('memory', Icons.bolt, l.pick('Memoria rápida', 'Quick recall')),
          item('recall', Icons.keyboard_outlined,
              l.pick('Escribir de memoria', 'Write from memory')),
          item('math', Icons.calculate_outlined,
              l.pick('Gimnasio de matemática', 'Math gym')),
          item('coder', Icons.build_outlined,
              l.pick('Ronda Coder', 'Coder round')),
          item('notebook', Icons.menu_book_outlined,
              '${l.t('notebook')}${due > 0 ? ' ($due)' : ''}'),
          item('dashboard', Icons.leaderboard_outlined, l.t('tip_dashboard')),
          if (Cloud.configured)
            item('account', Icons.account_circle_outlined, l.t('tip_account')),
          if (Cloud.configured && Cloud.instance.isAdmin)
            item(
                'admin', Icons.admin_panel_settings_outlined, l.t('tip_admin')),
          item('sound', Icons.music_note_outlined, l.t('sound_title')),
          item('lang', Icons.translate, l.isEs ? 'English' : 'Español'),
        ])
          if (!games || _gameItems.contains(e.value)) e,
      ],
    );
  }

  static const _gameItems = {
    'trace',
    'cspj',
    'atcoder',
    'ioi',
    'memory',
    'recall',
    'math',
    'coder',
  };

  Widget _langButton() {
    final l = L.instance;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.translate),
      tooltip: l.t('tip_language'),
      onSelected: (v) => l.setLang(v),
      itemBuilder: (c) => const [
        PopupMenuItem(value: 'es', child: Text('Español')),
        PopupMenuItem(value: 'en', child: Text('English')),
      ],
    );
  }

  void _openShop() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const BadgeShopScreen()));

  Widget _profileChip() {
    final p = Progress.instance.active;
    final worn = badgeById(Progress.instance.equippedBadge);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Tooltip(
        message: '${p?.name ?? 'Jugador'} · ${L.instance.t('tip_profile')}',
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => ProfilePicker.show(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.cardEdge),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(p?.emoji ?? '🐯', style: const TextStyle(fontSize: 16)),
                if (worn != null) ...[
                  const SizedBox(width: 4),
                  BadgeArt(worn, size: 22),
                ],
                // Phones: the name lives in the tooltip, so the stars and
                // Miaudólares fit next to the title.
                if (MediaQuery.sizeOf(context).width >= 480) ...[
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 90),
                    child: Text(
                      p?.name ?? 'Jugador',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                const Icon(Icons.swap_horiz, size: 14, color: AppTheme.textLo),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _phaseHeader(Phase ph) {
    final l = L.instance;
    final p = Progress.instance;
    final open = phaseOpen(ph, p);
    final soon = ph.worlds.isEmpty;
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: open ? AppTheme.accent : AppTheme.cardEdge, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              '${open ? '🚩' : '🔒'} ${l.pick('Fase', 'Phase')} ${ph.n} · ${l.pick(ph.titleEs, ph.titleEn)}',
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: Color(ph.color))),
          Text(l.pick(ph.descEs, ph.descEn),
              style: const TextStyle(color: AppTheme.textLo, fontSize: 12)),
          if (!open && !soon) ...[
            const SizedBox(height: 8),
            Text(
                l.pick(
                    'Se abre al ganar los jefes de la Fase ${ph.n - 1}… o aprobando el examen para saltar.',
                    'Opens when you beat the Phase ${ph.n - 1} bosses… or pass the skip exam.'),
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Tooltip(
              message: l.pick(
                  'Problemas de la fase anterior, sin pistas y con reloj',
                  'Previous phase problems, no hints, with a clock'),
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.school, size: 16),
                label: Text(p.examActive && p.examPhase == ph.n
                    ? l.pick('Seguir el examen', 'Resume the exam')
                    : l.pick('Examen para saltar', 'Skip exam')),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PhaseExamScreen(phase: ph))),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _worldSection(World w) {
    final l = L.instance;
    final progress = Progress.instance;
    final solvedInWorld =
        w.levels.where((lv) => progress.of(lv.id).solved).length;
    final ph = phaseOfWorld(w.id);
    final worldUnlocked = w.levels.any((lv) => progress.isUnlocked(lv, w)) &&
        (ph == null || phaseOpen(ph, progress));

    final mood = worldMood(w.id);
    final section = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mood != WorldMood.normal)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              mood == WorldMood.water
                  ? l.pick('🐟 Zona acuática · La pecera del gato',
                      '🐟 Water zone · The cat\'s fishbowl')
                  : l.pick(
                      '🦇 🪨 Zona de la cueva: el laberinto suena distinto',
                      '🦇 🪨 Cave zone: the maze sounds different'),
              style: TextStyle(
                  color: mood == WorldMood.water
                      ? const Color(0xFFE8F8FF)
                      : const Color(0xFFD9C3A0),
                  fontWeight: FontWeight.w700,
                  fontSize: 12),
            ),
          ),
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.cardEdge),
              ),
              child: Text(w.icon,
                  style:
                      const TextStyle(fontSize: 17, color: AppTheme.accent2)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.pick(w.titleEs, w.titleEn),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(l.pick(w.descEs, w.descEn),
                      style: const TextStyle(
                          color: AppTheme.textLo, fontSize: 12)),
                ],
              ),
            ),
            Text('$solvedInWorld/${w.levels.length}',
                style: const TextStyle(color: AppTheme.textLo, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 10),
        if (!worldUnlocked)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                const Icon(Icons.lock, size: 14, color: AppTheme.textLo),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(l.t('world_locked_msg'),
                      style: const TextStyle(
                          color: AppTheme.textLo, fontSize: 12)),
                ),
              ],
            ),
          ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < w.levels.length; i++) _levelNode(w, i),
          ],
        ),
      ],
    );
    if (mood == WorldMood.normal) {
      return Padding(
          padding: const EdgeInsets.only(bottom: 18), child: section);
    }
    if (mood == WorldMood.water) {
      // A fishbowl: air strip with a wavy surface, a cat peeking in,
      // and fish swimming at the bottom.
      return Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(10), bottom: Radius.circular(26)),
          border: Border.all(color: const Color(0xFF9EC9E0), width: 4),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFBFE9FF),
              Color(0xFFBFE9FF),
              Color(0xFF4FB3E8),
              Color(0xFF1F7DC4),
              Color(0xFF175E9C),
            ],
            stops: [0, 0.06, 0.07, 0.6, 1],
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(6), bottom: Radius.circular(22)),
          child: Stack(children: [
            const Positioned(
              top: -4,
              left: 0,
              right: 0,
              child:
                  Center(child: Text('🐱🐾', style: TextStyle(fontSize: 26))),
            ),
            const Positioned(
              right: 14,
              bottom: 8,
              child: Text('🫧  🐟   🏰', style: TextStyle(fontSize: 24)),
            ),
            const Positioned(
              right: 90,
              top: 40,
              child: Text('🫧\n  🫧', style: TextStyle(fontSize: 14)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 30, 12, 40),
              child: section,
            ),
          ]),
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A2E24), Color(0xFF1C1612)],
        ),
        border: Border.all(color: const Color(0xFF8A7458), width: 1.4),
      ),
      child: section,
    );
  }

  Widget _levelNode(World world, int index) {
    final level = world.levels[index];
    final progress = Progress.instance;
    final p = progress.of(level.id);
    final ph = phaseOfWorld(world.id);
    final unlocked = progress.isUnlocked(level, world) &&
        (ph == null || phaseOpen(ph, progress));

    return Tooltip(
      message: unlocked
          ? '${L.instance.t('tip_play_level')}: ${L.instance.pick(level.titleEs, level.titleEn)}'
          : L.instance.t('tip_locked_level'),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: unlocked
            ? () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LevelScreen(level: level)),
                );
              }
            : null,
        child: Container(
          width: 108,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: unlocked
                ? switch (worldMood(world.id)) {
                    WorldMood.water => const Color(0x664FB3E8),
                    WorldMood.cave => const Color(0xFF4A3C2F),
                    WorldMood.normal => AppTheme.card,
                  }
                : switch (worldMood(world.id)) {
                    WorldMood.water => const Color(0x33175E9C),
                    WorldMood.cave => const Color(0xFF2B231C),
                    WorldMood.normal => AppTheme.bgAlt,
                  },
            gradient: worldMood(world.id) == WorldMood.water && unlocked
                ? const RadialGradient(
                    center: Alignment(-0.5, -0.6),
                    radius: 1.1,
                    colors: [
                      Color(0x99E8F8FF),
                      Color(0x664FB3E8),
                      Color(0x331F7DC4),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(
                worldMood(world.id) == WorldMood.water ? 34 : 14),
            border: Border.all(
              color: p.solved
                  ? AppTheme.good.withValues(alpha: 0.6)
                  : unlocked
                      ? (p.attempts > 0
                          ? AppTheme.bad.withValues(alpha: 0.8)
                          : level.boss
                              ? AppTheme.accent2
                              : AppTheme.cardEdge)
                      : AppTheme.cardEdge.withValues(alpha: 0.4),
              width: level.boss || (unlocked && p.attempts > 0) ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (level.boss)
                    const Icon(Icons.local_fire_department,
                        size: 14, color: AppTheme.bad),
                  Text(
                    level.boss
                        ? L.instance.t('boss')
                        : '${L.instance.t('level')} ${index + 1}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: unlocked ? AppTheme.textHi : AppTheme.textLo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Icon(
                !unlocked
                    ? Icons.lock_outline
                    : p.solved
                        ? Icons.check_circle_outline
                        : Icons.sports_esports_outlined,
                size: 22,
                color: !unlocked
                    ? AppTheme.textLo.withValues(alpha: 0.4)
                    : p.solved
                        ? AppTheme.good
                        : AppTheme.accent,
              ),
              const SizedBox(height: 6),
              Tooltip(
                message: starsSummary(level, p.starMask),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StarsRow(stars: p.stars, size: 13),
                    if (p.starMask & kStarHat != 0)
                      const Text(' 🧢', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Come back tomorrow before 15:30" with a live countdown.
class _EarlyCountdown extends StatefulWidget {
  const _EarlyCountdown(this.deadline);
  final DateTime deadline;

  @override
  State<_EarlyCountdown> createState() => _EarlyCountdownState();
}

class _EarlyCountdownState extends State<_EarlyCountdown> {
  late final Timer _t =
      Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.instance;
    final d = widget.deadline;
    final left = d.difference(DateTime.now());
    final h = left.inHours, m = left.inMinutes % 60;
    final hm = '${d.hour}:${d.minute.toString().padLeft(2, '0')}';
    final fr = Progress.instance.earlyFromAt;
    final soon = fr != null && fr.isAfter(DateTime.now());
    final sl = soon ? fr.difference(DateTime.now()) : Duration.zero;
    final fhm =
        soon ? '${fr.hour}:${fr.minute.toString().padLeft(2, '0')}' : '';
    return Tooltip(
      message: Progress.instance.earlyIsToday
          ? l.pick(
              'Ganá un nivel antes de esa hora y te llevás un premio sorpresa, distinto cada vez',
              'Win a level before then to get a surprise prize, different every time')
          : l.pick(
              'Entrá mañana antes de esa hora y ganás un premio sorpresa, distinto cada vez',
              'Come back tomorrow before then to win a surprise prize, different every time'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFFF7A3D), Color(0xFFFFC857)]),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          soon
              ? l.pick(
                  '🌅 Premio madrugador de hoy: empieza a las $fhm (faltan ${sl.inHours}h ${sl.inMinutes % 60}min) · ganá un nivel antes de las $hm',
                  '🌅 Today\'s early-bird prize: starts at $fhm (${sl.inHours}h ${sl.inMinutes % 60}min) · win a level before $hm')
              : Progress.instance.earlyIsToday
                  ? l.pick(
                      '🌅 Premio madrugador de hoy: ganá un nivel antes de las $hm · faltan ${h}h ${m}min',
                      '🌅 Today\'s early-bird prize: win a level before $hm · ${h}h ${m}min left')
                  : l.pick(
                      '🌅 Premio madrugador: entrá mañana antes de las $hm · faltan ${h}h ${m}min',
                      '🌅 Early-bird prize: come back tomorrow before $hm · ${h}h ${m}min left'),
          style: const TextStyle(
              color: Color(0xFF3A1A00),
              fontWeight: FontWeight.w800,
              fontSize: 12),
        ),
      ),
    );
  }
}

/// 'early_today@1530' → deadline today at 15:30; plain 'early_today' → null.
DateTime? earlyTodayUntil(String action, DateTime now) {
  final m = RegExp(r'@(\d\d)(\d\d)$').firstMatch(action);
  if (m == null) return null;
  return DateTime(
      now.year, now.month, now.day, int.parse(m[1]!), int.parse(m[2]!));
}

/// Topic 'day:20261030' + action 'early_on@1500' → 2026-10-30 15:00.
DateTime? earlyOnDeadline(String topic, String action) {
  final d = RegExp(r'^day:(\d{4})(\d\d)(\d\d)$').firstMatch(topic);
  final t = RegExp(r'^early_on@(\d\d)(\d\d)$').firstMatch(action);
  if (d == null || t == null) return null;
  return DateTime(int.parse(d[1]!), int.parse(d[2]!), int.parse(d[3]!),
      int.parse(t[1]!), int.parse(t[2]!));
}

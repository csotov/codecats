import 'package:flutter/material.dart';

import '../data/christmas.dart';
import '../data/halloween.dart';
import '../l10n.dart';
import '../services/progress.dart';
import '../services/sfx.dart';
import 'christmas_scene.dart';
import 'christmas_hunt.dart';
import 'keyboard_scroll.dart';
import 'level_intro.dart';
import 'sound_panel.dart';

class ChristmasScreen extends StatefulWidget {
  const ChristmasScreen({super.key});

  @override
  State<ChristmasScreen> createState() => _ChristmasScreenState();
}

class _ChristmasScreenState extends State<ChristmasScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    Sfx.carol('taller');
  }

  @override
  void dispose() {
    _scroll.dispose();
    Sfx.menu();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.instance, p = Progress.instance;
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) {
        final solved = kChristmasLevels
            .where((lv) => p.levels[lv.id]?.solved == true)
            .length;
        final souvenirs =
            kHalloweenLevels.where((lv) => p.levels[lv.id]?.solved == true);
        return Scaffold(
          backgroundColor: const Color(0xff0c2425),
          appBar: AppBar(
              title: Text(l.pick('Taller de Navidad', 'Christmas Workshop')),
              actions: const [MusicButton()]),
          body: KeyboardScroll(
              controller: _scroll,
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: ChristmasScene(
                              finale: solved == kChristmasLevels.length))),
                  Card(
                      color: const Color(0xff18423a),
                      child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  l.pick('🎄 Encendé el árbol',
                                      '🎄 Light up the tree'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall),
                              const SizedBox(height: 8),
                              Text(l.pick(
                                  'Los primeros cinco retos encienden el árbol y te dan la Estrella del Taller. Después, seguí el camino al Polo para ganar la Estrella Polar y terminá con los retos de la Fiesta de Fin de Año.',
                                  'The first five challenges light the tree and earn the Workshop Star. Then follow the road to the Pole to earn the North Star and finish with the New Year Party challenges.')),
                              const SizedBox(height: 12),
                              const ChristmasLights(),
                            ],
                          ))),
                  for (final (i, lv) in kChristmasLevels.indexed) ...[
                    if (i == kWorkshopLength)
                      const HiddenChristmasFind(ChristmasFind.workshop),
                    if (i == 0 || i == kWorkshopLength || i == kNorthStarLength)
                      Padding(
                          padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
                          child: Text(
                              i == 0
                                  ? l.pick('1 · El Taller', '1 · The Workshop')
                                  : i == kWorkshopLength
                                      ? l.pick('2 · Camino al Polo',
                                          '2 · Road to the Pole')
                                      : l.pick('3 · Fiesta de Fin de Año',
                                          '3 · New Year Party'),
                              style: Theme.of(context).textTheme.titleLarge)),
                    Builder(builder: (context) {
                      final lp = p.levels[lv.id];
                      final open = i == 0 ||
                          lp?.solved == true ||
                          p.levels[kChristmasLevels[i - 1].id]?.solved == true;
                      return Card(
                          child: ListTile(
                        enabled: open,
                        leading: Icon(
                            !open
                                ? Icons.lock_outline
                                : lv.boss
                                    ? Icons.workspace_premium
                                    : lp?.solved == true
                                        ? Icons.star
                                        : Icons.card_giftcard,
                            color: open ? Colors.amber : Colors.white38),
                        title: Text(
                            '${i + 1}. ${lv.boss ? '${l.t('boss')} · ' : ''}${l.pick(lv.titleEs, lv.titleEn)}'),
                        subtitle: Text(!open
                            ? l.pick('Completá el reto anterior',
                                'Finish the previous challenge')
                            : lp?.solved == true
                                ? '★' * lp!.stars
                                : l.pick(lv.storyEs, lv.storyEn)),
                        onTap: open
                            ? () => Navigator.push(context, levelRoute(lv))
                            : null,
                      ));
                    }),
                  ],
                  if (souvenirs.isNotEmpty)
                    ExpansionTile(
                        title: Text(l.pick(
                            'Recuerdos de Halloween', 'Halloween keepsakes')),
                        children: [
                          for (final lv in souvenirs)
                            ListTile(
                                title: Text(l.pick(lv.titleEs, lv.titleEn)),
                                trailing: Text('★' * p.levels[lv.id]!.stars)),
                        ]),
                ],
              )),
        );
      },
    );
  }
}

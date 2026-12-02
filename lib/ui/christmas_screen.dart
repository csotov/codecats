import 'package:flutter/material.dart';

import '../data/christmas.dart';
import '../data/halloween.dart';
import '../l10n.dart';
import '../services/progress.dart';
import '../services/sfx.dart';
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
    Sfx.cozy();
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
        final count = kChristmasLevels.length;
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
                                  'Cada reto de C++ enciende una luz. Al encenderlas todas ganás la medalla Estrella del Taller.',
                                  'Each C++ challenge lights a bulb. Light them all to earn the Workshop Star medal.')),
                              const SizedBox(height: 12),
                              Row(children: [
                                for (final lv in kChristmasLevels)
                                  Icon(Icons.lightbulb,
                                      color: p.levels[lv.id]?.solved == true
                                          ? Colors.amber
                                          : Colors.white24)
                              ]),
                              Text(l.pick('$solved de $count luces encendidas',
                                  '$solved of $count lights on')),
                            ],
                          ))),
                  for (final (i, lv) in kChristmasLevels.indexed)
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
                                : lp?.solved == true
                                    ? Icons.star
                                    : Icons.card_giftcard,
                            color: open ? Colors.amber : Colors.white38),
                        title:
                            Text('${i + 1}. ${l.pick(lv.titleEs, lv.titleEn)}'),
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

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../services/cloud.dart';
import '../services/progress.dart';
import 'hat_celebration.dart';

enum ChristmasFind {
  map('Cascabel de Luna', 'Luna’s sleigh bell', false, Color(0xffd64f58)),
  workshop(
      'Pipo, el iluminador', 'Pip the lamplighter', true, Color(0xff279577)),
  collection(
      'Menta, la cuidadora', 'Mint the cat keeper', true, Color(0xffbb5668)),
  hats('Bufanda de medianoche', 'Midnight scarf', false, Color(0xff748bc7)),
  notebook(
      'Copito, el escriba', 'Snowflake the scribe', true, Color(0xff6785b4)),
  olympiad('Brújula del Polo', 'North Pole compass', false, Color(0xff319887));

  const ChristmasFind(this.es, this.en, this.elf, this.color);
  final String es, en;
  final bool elf;
  final Color color;
}

String christmasFindCount(Progress p) {
  final count =
      ChristmasFind.values.where((s) => p.foundChristmas(s.name)).length;
  return '$count/${ChristmasFind.values.length}';
}

/// Pays the sleigh-crew prize the first time every spot is found
/// (also for finds made before the prize existed). True when shown.
Future<bool> claimSleighPrize(BuildContext context) async {
  final p = Progress.instance, l = L.instance;
  if (!p.claimHuntPrize(ChristmasFind.values.map((s) => s.name))) {
    return false;
  }
  Cloud.instance.log('christmas_hunt_prize',
      data: {'hats': Progress.kHuntHats, 'coins': Progress.kHuntCoins});
  await HatCelebration.show(context,
      coins: Progress.kHuntCoins + Progress.kHatCoins * Progress.kHuntHats,
      total: p.hats,
      hats: Progress.kHuntHats,
      title: l.pick('¡Equipo del trineo completo!', 'Sleigh crew complete!'),
      subtitle: l.pick(
          'Encontraste los 3 regalos y los 3 duendes: +${Progress.kHuntHats} gorritos y +${Progress.kHuntCoins} Miaudólares',
          'You found all 3 gifts and 3 elves: +${Progress.kHuntHats} caps and +${Progress.kHuntCoins} Miaudólares'));
  return true;
}

class HiddenChristmasFind extends StatelessWidget {
  const HiddenChristmasFind(this.spot, {super.key});
  final ChristmasFind spot;

  @override
  Widget build(BuildContext context) {
    final l = L.instance, p = Progress.instance;
    return Align(
      alignment: spot.elf ? Alignment.centerRight : Alignment.centerLeft,
      child: ListenableBuilder(
          listenable: p,
          builder: (ctx, _) {
            final found = p.foundChristmas(spot.name);
            final name = l.pick(spot.es, spot.en);
            return IconButton(
              tooltip: found
                  ? name
                  : l.pick('Investigar el adorno', 'Inspect the ornament'),
              icon: found
                  ? const Icon(Icons.star_rounded,
                      color: Color(0xffffd987), size: 25)
                  : CustomPaint(
                      size: const Size(36, 36), painter: _Ornament(spot)),
              onPressed: () async {
                final fresh = p.findChristmas(spot.name);
                if (fresh) {
                  Cloud.instance
                      .log('christmas_find', data: {'spot': spot.name});
                }
                await showDialog<void>(
                    context: ctx,
                    builder: (dialog) => AlertDialog(
                          scrollable: true,
                          title: Text(fresh
                              ? l.pick('¡Lo encontraste!', 'You found it!')
                              : name),
                          content:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            CustomPaint(
                                size: const Size(108, 108),
                                painter: _Ornament(spot)),
                            if (fresh)
                              Text(name,
                                  style: Theme.of(ctx).textTheme.titleLarge,
                                  textAlign: TextAlign.center),
                            const SizedBox(height: 8),
                            Text(
                                '${l.pick('Sorpresas del Polo', 'North Pole surprises')}: ${christmasFindCount(p)}'),
                            if (ChristmasFind.values
                                .every((s) => p.foundChristmas(s.name)))
                              Text(
                                  p.huntPrizeClaimed
                                      ? l.pick(
                                          '¡Encontraste todo el equipo del trineo! Ya cobraste tu premio.',
                                          'You found the whole sleigh crew! Prize already claimed.')
                                      : l.pick(
                                          '¡Encontraste todo el equipo del trineo! Cerrá para recibir tu premio.',
                                          'You found the whole sleigh crew! Close to get your prize.'),
                                  textAlign: TextAlign.center),
                          ]),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(dialog),
                                child: Text(l.pick(
                                    'Seguir explorando', 'Keep exploring')))
                          ],
                        ));
                if (fresh && ctx.mounted) await claimSleighPrize(ctx);
              },
            );
          }),
    );
  }
}

/// Tiny storybook ornaments, painted as vectors so the reveal stays sharp.
class _Ornament extends CustomPainter {
  const _Ornament(this.spot);
  final ChristmasFind spot;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 60, size.height / 60);
    final p = Paint()..isAntiAlias = true;
    const cream = Color(0xffffe6b0), ink = Color(0xff20323b);
    void oval(double x, double y, double w, double h, Color col) => c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        p..color = col);
    void box(double x, double y, double w, double h, Color col) => c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h), const Radius.circular(2)),
        p..color = col);
    oval(30, 51, 48, 6, const Color(0x55315b68));
    if (spot.elf) {
      oval(30, 47, 29, 12, spot.color);
      oval(15, 33, 13, 8, cream);
      oval(45, 33, 13, 8, cream);
      oval(30, 33, 29, 26, const Color(0xfff1ba8d));
      oval(24, 33, 3.4, 4, ink);
      oval(35, 33, 3.4, 4, ink);
      oval(29.5, 39, 6, 3, const Color(0xffb75b58));
      final hat = Path()
        ..moveTo(12, 29)
        ..quadraticBezierTo(19, 2, 48, 6)
        ..quadraticBezierTo(38, 11, 44, 26)
        ..close();
      c.drawPath(hat, p..color = spot.color);
      box(13, 25, 32, 5, cream);
      oval(48, 7, 7, 7, cream);
    } else {
      box(12, 29, 36, 22, spot.color);
      box(9, 24, 42, 8, spot.color);
      box(27, 24, 6, 27, cream);
      c.drawLine(
          const Offset(12, 32),
          const Offset(48, 32),
          p
            ..color = const Color(0x44000000)
            ..strokeWidth = 1.5);
      for (final dx in [-1, 1]) {
        final bow = Path()
          ..moveTo(30, 24)
          ..quadraticBezierTo(30 + dx * 22, 22, 30 + dx * 11, 12)
          ..quadraticBezierTo(30 + dx * 4, 8, 30, 24);
        c.drawPath(
            bow,
            p
              ..color = cream
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3);
        p.style = PaintingStyle.fill;
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Ornament oldDelegate) => oldDelegate.spot != spot;
}

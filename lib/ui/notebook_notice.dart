import 'package:flutter/material.dart';

import '../l10n.dart';
import '../services/progress.dart';

class NotebookNotice extends StatelessWidget {
  const NotebookNotice({super.key, required this.onOpen});
  final VoidCallback onOpen;

  static const id = 'notebook_five_caps';
  static const _gold = Color(0xffffda76);
  static const _ink = Color(0xff352606);

  static String get _headline {
    const hats = Progress.kNotebookBonusHats;
    return L.instance.pick(
        '¡Ganá hasta $hats gorritos extra!', 'Earn up to $hats extra caps!');
  }

  static String get _open =>
      L.instance.pick('Abrir el cuaderno', 'Open the notebook');

  static Future<bool?> show(BuildContext context) {
    final l = L.instance;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            scrollable: true,
            icon: const Icon(Icons.menu_book_rounded, size: 48, color: _gold),
            title: Text(l.t('notebook'), textAlign: TextAlign.center),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(_headline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.w900, color: _gold)),
              const SizedBox(height: 12),
              Text(l.t('notebook_practice')),
              const SizedBox(height: 8),
              Text(l.notebookHatRule(Progress.kNotebookBonusHats)),
            ]),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l.pick('Ahora no', 'Not now'))),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(_open)),
            ],
          )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _gold,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.menu_book_rounded, size: 20, color: _ink),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(L.instance.t('notebook'),
                      style: const TextStyle(
                          color: _ink, fontWeight: FontWeight.w700))),
            ]),
            Text(_headline,
                style: const TextStyle(
                    color: _ink, fontSize: 24, fontWeight: FontWeight.w900)),
            Text(L.instance.t('notebook_practice'),
                style: const TextStyle(color: _ink)),
            const SizedBox(height: 6),
            Text('$_open →',
                style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline)),
          ]),
        ),
      ),
    );
  }
}

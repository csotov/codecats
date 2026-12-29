import 'package:flutter/material.dart';

import '../data/departamental_steps.dart';
import '../data/obi_models.dart';
import '../services/cloud.dart';
import '../services/file_io.dart';
import '../services/open_url.dart';
import '../services/progress.dart';
import 'obi_sim_screen.dart';

class DepartamentalPractice extends StatelessWidget {
  const DepartamentalPractice({super.key, required this.task});
  final ObiTask task;

  @override
  Widget build(BuildContext context) {
    final steps = kDepartamentalSteps[task.id]!;
    return Scaffold(
      appBar: AppBar(title: Text(task.title)),
      body: ListenableBuilder(
          listenable: Progress.instance,
          builder: (context, _) =>
              ListView(padding: const EdgeInsets.all(16), children: [
                Text(task.meme, style: Theme.of(context).textTheme.titleLarge),
                const Text(
                    'Primero resolvé un ejemplo sin código. Podés parar después de cualquier paso: se guarda tu avance.'),
                for (var i = 0; i < steps.length; i++)
                  _StepCard(taskId: task.id, index: i, step: steps[i]),
                if (canUseFiles)
                  TextButton.icon(
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      onPressed: () => openUrl('obi-2026/${task.file}.pdf'),
                      label: const Text(
                          'Leer el enunciado original de la OBI (PDF)')),
                const Divider(),
                Text('Ahora con C++',
                    style: Theme.of(context).textTheme.titleLarge),
                const Text(
                    'Elegí una subtarea para empezar. Cada una da puntos si pasan todos sus casos de práctica. Son casos de CodeCats, no los casos secretos ni el puntaje de la OBI.'),
                for (final (i, st) in task.subtasks.indexed)
                  ListTile(
                      dense: true,
                      title: Text('Subtarea ${i + 1} · ${st.label}'),
                      subtitle: const Text('Ensayar solo esta parte'),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  ObiSimScreen(task: task, focusSubtask: i))),
                      trailing: Text(
                          '${Progress.instance.scores[task.scoreKey(i)] ?? 0}/${st.pts}')),
                FilledButton.icon(
                    icon: const Icon(Icons.code),
                    label: const Text('Practicar con el grader'),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ObiSimScreen(task: task)))),
              ])),
    );
  }
}

class _StepCard extends StatefulWidget {
  const _StepCard(
      {required this.taskId, required this.index, required this.step});
  final String taskId;
  final int index;
  final ReadingStep step;
  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  final _input = TextEditingController();
  String? _feedback;
  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _check() {
    final value = int.tryParse(_input.text.trim().replaceAll('−', '-'));
    if (value == null) {
      setState(() => _feedback = 'Escribí un número para comprobar tu idea.');
      return;
    }
    final ok = value == widget.step.answer;
    Cloud.instance.log('obi_reading_attempt',
        levelId: widget.taskId,
        data: {'step': widget.index + 1, 'ok': ok, 'answer': value});
    if (ok) {
      Progress.instance
          .recordScore(stepScoreKey(widget.taskId, widget.index), 1);
    }
    setState(() => _feedback = ok ? null : widget.step.hint);
  }

  @override
  Widget build(BuildContext context) {
    final done =
        (Progress.instance.scores[stepScoreKey(widget.taskId, widget.index)] ??
                0) >
            0;
    return Card(
        child: ExpansionTile(
      initiallyExpanded: widget.index == 0 && !done,
      leading: Icon(done ? Icons.check_circle : Icons.edit_outlined),
      title: Text('${widget.index + 1}. ${widget.step.title}'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.step.question),
        if (!done) ...[
          TextField(
              controller: _input,
              onSubmitted: (_) => _check(),
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: const InputDecoration(labelText: 'Tu respuesta')),
          TextButton(onPressed: _check, child: const Text('Comprobar')),
        ],
        if (done || _feedback != null)
          Semantics(
              liveRegion: true,
              child: Text(done ? '¡Bien! ${widget.step.why}' : _feedback!)),
      ],
    ));
  }
}

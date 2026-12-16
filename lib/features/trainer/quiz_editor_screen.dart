import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

/// Editable draft of one multiple-choice question.
class _DraftQuestion {
  _DraftQuestion([QuizQuestion? q])
    : text = TextEditingController(text: q?.text),
      options = [
        for (final o in q?.options ?? const ['', ''])
          TextEditingController(text: o),
      ],
      answer = q?.answer ?? 0;

  final TextEditingController text;
  final List<TextEditingController> options;
  int answer;

  void dispose() {
    text.dispose();
    for (final o in options) {
      o.dispose();
    }
  }

  QuizQuestion toQuestion() {
    final opts = options.map((o) => o.text.trim()).toList();
    return QuizQuestion(
      text: text.text.trim(),
      options: opts,
      answer: answer.clamp(0, opts.length - 1),
    );
  }
}

class QuizEditorScreen extends ConsumerStatefulWidget {
  const QuizEditorScreen({required this.courseId, this.quiz, super.key});

  final String courseId;
  final Quiz? quiz;

  @override
  ConsumerState<QuizEditorScreen> createState() => _QuizEditorScreenState();
}

class _QuizEditorScreenState extends ConsumerState<QuizEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.quiz?.title);
  late final _url = TextEditingController(text: widget.quiz?.externalUrl);
  late final _pass = TextEditingController(
    text: '${widget.quiz?.passMark ?? 60}',
  );
  late QuizType _type = widget.quiz?.type ?? QuizType.internal;
  late final List<_DraftQuestion> _questions = [
    for (final q in widget.quiz?.questions ?? const <QuizQuestion>[])
      _DraftQuestion(q),
  ];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (_questions.isEmpty) _questions.add(_DraftQuestion());
  }

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _pass.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final user = ref.read(currentUserProvider)!;
    final quiz = Quiz(
      id: widget.quiz?.id ?? '',
      courseId: widget.courseId,
      trainerId: widget.quiz?.trainerId ?? user.id,
      title: _title.text.trim(),
      type: _type,
      externalUrl: _type == QuizType.external ? _url.text.trim() : '',
      questions: _type == QuizType.internal
          ? _questions.map((q) => q.toQuestion()).toList()
          : const [],
      passMark: (int.tryParse(_pass.text) ?? 60).clamp(0, 100),
    );
    setState(() => _busy = true);
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).saveQuiz(quiz),
    );
    ref.invalidate(quizzesProvider(widget.courseId));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (!await confirmDialog(context, context.l10n.confirmDelete) || !mounted) {
      return;
    }
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).deleteQuiz(widget.quiz!.id),
    );
    ref.invalidate(quizzesProvider(widget.courseId));
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l.requiredField : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz == null ? l.addQuiz : l.editQuiz),
        actions: [
          if (widget.quiz != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            MaxWidth(
              width: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _title,
                    decoration: InputDecoration(labelText: l.quizTitle),
                    validator: required,
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<QuizType>(
                    segments: [
                      ButtonSegment(
                        value: QuizType.internal,
                        icon: const Icon(Icons.quiz_outlined),
                        label: Text(l.internalQuiz),
                      ),
                      ButtonSegment(
                        value: QuizType.external,
                        icon: const Icon(Icons.open_in_new),
                        label: Text(l.externalLink),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                  ),
                  const SizedBox(height: 16),
                  if (_type == QuizType.external)
                    TextFormField(
                      controller: _url,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: l.externalUrl,
                        helperText: l.externalUrlHint,
                        prefixIcon: const Icon(Icons.link),
                      ),
                      validator: (v) =>
                          (v == null || !v.trim().startsWith('http'))
                          ? l.requiredField
                          : null,
                    )
                  else ...[
                    TextFormField(
                      controller: _pass,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l.passMark),
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < _questions.length; i++)
                      _QuestionCard(
                        key: ObjectKey(_questions[i]),
                        index: i,
                        draft: _questions[i],
                        onChanged: () => setState(() {}),
                        onRemove: _questions.length == 1
                            ? null
                            : () => setState(() {
                                _questions.removeAt(i).dispose();
                              }),
                      ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add),
                      label: Text(l.addQuestion),
                      onPressed: () =>
                          setState(() => _questions.add(_DraftQuestion())),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _busy ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(l.save),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.draft,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int index;
  final _DraftQuestion draft;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l.requiredField : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  l.questionN(index + 1),
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (onRemove != null)
                  IconButton(
                    tooltip: l.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onRemove,
                  ),
              ],
            ),
            TextFormField(
              controller: draft.text,
              decoration: InputDecoration(labelText: l.questionN(index + 1)),
              validator: required,
            ),
            const SizedBox(height: 8),
            Text(
              l.correctAnswerHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            RadioGroup<int>(
              groupValue: draft.answer,
              onChanged: (v) {
                draft.answer = v ?? 0;
                onChanged();
              },
              child: Column(
                children: [
                  for (var o = 0; o < draft.options.length; o++)
                    Row(
                      children: [
                        Radio<int>(value: o),
                        Expanded(
                          child: TextFormField(
                            controller: draft.options[o],
                            decoration: InputDecoration(
                              labelText: l.optionN(o + 1),
                              isDense: true,
                            ),
                            validator: required,
                          ),
                        ),
                        if (draft.options.length > 2)
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              draft.options.removeAt(o).dispose();
                              if (draft.answer >= draft.options.length) {
                                draft.answer = 0;
                              }
                              onChanged();
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
            if (draft.options.length < 6)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(l.addOption),
                  onPressed: () {
                    draft.options.add(TextEditingController());
                    onChanged();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

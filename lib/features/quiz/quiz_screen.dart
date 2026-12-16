import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

/// Auto-graded multiple-choice quiz. The attempt is saved for the trainer.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({required this.quiz, super.key});

  final Quiz quiz;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late List<int?> _answers;
  int _page = 0;
  QuizAttempt? _result;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _answers = List<int?>.filled(widget.quiz.questions.length, null);
    _page = 0;
    _result = null;
  }

  Future<void> _submit() async {
    if (_answers.contains(null)) {
      context.toast(context.l10n.answerAll);
      return;
    }
    final user = ref.read(currentUserProvider)!;
    final qs = widget.quiz.questions;
    var score = 0;
    for (var i = 0; i < qs.length; i++) {
      if (_answers[i] == qs[i].answer) score++;
    }
    final attempt = QuizAttempt(
      id: '',
      quizId: widget.quiz.id,
      courseId: widget.quiz.courseId,
      userId: user.id,
      userName: user.name,
      score: score,
      total: qs.length,
      at: DateTime.now(),
    );
    setState(() => _busy = true);
    await runGuarded(
      context,
      () => ref.read(backendProvider).saveAttempt(attempt),
    );
    ref
      ..invalidate(myAttemptsProvider)
      ..invalidate(courseAttemptsProvider(widget.quiz.courseId));
    if (mounted) {
      setState(() {
        _busy = false;
        _result = attempt;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final quiz = widget.quiz;
    return Scaffold(
      appBar: AppBar(title: Text(quiz.title)),
      body: quiz.questions.isEmpty
          ? EmptyView(icon: Icons.quiz_outlined, message: l.noQuizzes)
          : MaxWidth(
              width: 720,
              child: _result == null ? _question(context) : _summary(context),
            ),
    );
  }

  Widget _question(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final qs = widget.quiz.questions;
    final q = qs[_page];
    final last = _page == qs.length - 1;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LinearProgressIndicator(
          value: (_page + 1) / qs.length,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
        Text(l.questionOf(_page + 1, qs.length), style: t.labelLarge),
        const SizedBox(height: 8),
        Text(
          q.text,
          style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        RadioGroup<int>(
          groupValue: _answers[_page],
          onChanged: (v) => setState(() => _answers[_page] = v),
          child: Column(
            children: [
              for (var i = 0; i < q.options.length; i++)
                Card(
                  child: RadioListTile<int>(
                    value: i,
                    title: Text(q.options[i]),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            if (_page > 0)
              OutlinedButton(
                onPressed: () => setState(() => _page--),
                child: Text(l.previous),
              ),
            const Spacer(),
            FilledButton(
              onPressed: _busy
                  ? null
                  : last
                  ? _submit
                  : () => setState(() => _page++),
              child: Text(last ? l.submit : l.next),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final r = _result!;
    final passed = r.percent >= widget.quiz.passMark;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(
          passed
              ? Icons.emoji_events_rounded
              : Icons.replay_circle_filled_rounded,
          size: 88,
          color: passed ? Colors.amber : Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 12),
        Text(
          l.yourScore(r.score, r.total, r.percent),
          textAlign: TextAlign.center,
          style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          passed ? l.passed : l.failed,
          textAlign: TextAlign.center,
          style: t.titleMedium,
        ),
        Text(
          l.passMarkLabel(widget.quiz.passMark),
          textAlign: TextAlign.center,
          style: t.bodySmall,
        ),
        const SizedBox(height: 24),
        for (var i = 0; i < widget.quiz.questions.length; i++)
          _ReviewTile(
            question: widget.quiz.questions[i],
            chosen: _answers[i],
            revealAnswer: passed,
          ),
        const SizedBox(height: 16),
        if (!passed)
          FilledButton.icon(
            icon: const Icon(Icons.replay),
            label: Text(l.retake),
            onPressed: () => setState(_reset),
          ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({
    required this.question,
    required this.chosen,
    required this.revealAnswer,
  });

  final QuizQuestion question;
  final int? chosen;

  /// Correct answers are revealed only after passing, so retakes stay fair.
  final bool revealAnswer;

  @override
  Widget build(BuildContext context) {
    final correct = chosen == question.answer;
    return Card(
      child: ListTile(
        leading: Icon(
          correct ? Icons.check_circle : Icons.cancel,
          color: correct ? Colors.green : Colors.red,
        ),
        title: Text(question.text),
        subtitle: revealAnswer ? Text(question.options[question.answer]) : null,
      ),
    );
  }
}

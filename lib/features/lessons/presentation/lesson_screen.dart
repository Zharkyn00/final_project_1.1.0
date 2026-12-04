import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/ui/confirm.dart';
import 'package:finwise/core/ui/state_views.dart';
import 'package:finwise/features/lessons/domain/lesson.dart';
import 'package:finwise/features/lessons/presentation/lessons_notifier.dart';

/// The lesson text and its quiz. Passing the quiz marks the lesson done.
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context) {
    final lesson = context.select((LessonsNotifier n) => n.byId(lessonId));
    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.search_off,
          title: 'This lesson is gone',
          actionLabel: 'Go back',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${lesson.minutes} min read · ${lesson.level.name}'),
          const SizedBox(height: 12),
          for (final p in lesson.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(p, style: theme.textTheme.bodyLarge),
            ),
          const Divider(height: 32),
          Text('Check yourself', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          QuizView(lesson: lesson),
        ],
      ),
    );
  }
}

class QuizView extends StatefulWidget {
  const QuizView({super.key, required this.lesson});

  final Lesson lesson;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  final Map<int, int> _answers = {};
  bool _checked = false;

  Future<void> _check() async {
    setState(() => _checked = true);
    if (!widget.lesson.passes(_answers)) {
      await HapticFeedback.heavyImpact();
      return;
    }
    await HapticFeedback.mediumImpact();
    if (!mounted) return;
    await context.read<LessonsNotifier>().markCompleted(widget.lesson.id);
    if (mounted) showMessage(context, 'Lesson complete! 🎉');
  }

  @override
  Widget build(BuildContext context) {
    final quiz = widget.lesson.quiz;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < quiz.length; i++)
          _QuestionCard(
            index: i,
            question: quiz[i],
            answer: _answers[i],
            checked: _checked,
            onAnswer: (a) => setState(() {
              _answers[i] = a;
              _checked = false;
            }),
          ),
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('quiz-check'),
          onPressed: _answers.length == quiz.length ? _check : null,
          child: const Text('Check answers'),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.answer,
    required this.checked,
    required this.onAnswer,
  });

  final int index;
  final QuizQuestion question;
  final int? answer;
  final bool checked;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final correct = question.isCorrect(answer);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${index + 1}. ${question.question}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var o = 0; o < question.options.length; o++)
                  ChoiceChip(
                    label: Text(question.options[o]),
                    selected: answer == o,
                    onSelected: (_) => onAnswer(o),
                  ),
              ],
            ),
            if (checked) ...[
              const SizedBox(height: 8),
              Text(
                correct ? '✓ ${question.explanation}' : '✗ Not quite — try again.',
                style: TextStyle(color: correct ? scheme.primary : scheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

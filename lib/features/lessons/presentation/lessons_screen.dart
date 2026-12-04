import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/core/ui/state_views.dart';
import 'package:finwise/features/lessons/domain/lesson.dart';
import 'package:finwise/features/lessons/presentation/lesson_screen.dart';
import 'package:finwise/features/lessons/presentation/lessons_notifier.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LessonsNotifier>().ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<LessonsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: switch (notifier.state) {
        Loading() => const LoadingView(label: 'Loading lessons…'),
        Empty() => EmptyView(
            title: 'No lessons yet',
            actionLabel: 'Reload',
            onAction: notifier.load,
          ),
        Failure(:final error) => ErrorView(error: error, onRetry: notifier.load),
        Ready() => const _LessonsContent(),
      },
    );
  }
}

class _LessonsContent extends StatelessWidget {
  const _LessonsContent();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<LessonsNotifier>();
    final lessons = notifier.visible;
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: _ProgressCard()),
        const SliverToBoxAdapter(child: _LevelChips()),
        if (lessons.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyView(
              icon: Icons.filter_alt_off,
              title: 'No lessons at this level',
              actionLabel: 'Show all',
              onAction: () => notifier.setLevel(null),
            ),
          )
        else
          _AdaptiveLessons(lessons: lessons),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context) {
    final done = context.select((LessonsNotifier n) => n.completedCount);
    final progress = context.select((LessonsNotifier n) => n.progress);
    final total = context.select((LessonsNotifier n) => n.totalCount);
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$done of $total lessons done',
              key: const Key('lessons-progress'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}

class _LevelChips extends StatelessWidget {
  const _LevelChips();

  @override
  Widget build(BuildContext context) {
    final level = context.select((LessonsNotifier n) => n.level);
    void pick(LessonLevel? l) => context.read<LessonsNotifier>().setLevel(l);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: level == null,
            onSelected: (_) => pick(null),
          ),
          ChoiceChip(
            key: const Key('chip-beginner'),
            label: const Text('Beginner'),
            selected: level == LessonLevel.beginner,
            onSelected: (_) => pick(LessonLevel.beginner),
          ),
          ChoiceChip(
            key: const Key('chip-intermediate'),
            label: const Text('Intermediate'),
            selected: level == LessonLevel.intermediate,
            onSelected: (_) => pick(LessonLevel.intermediate),
          ),
        ],
      ),
    );
  }
}

/// A list on phones (height follows the font size), a grid from 600 px.
class _AdaptiveLessons extends StatelessWidget {
  const _AdaptiveLessons({required this.lessons});

  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        if (constraints.crossAxisExtent < 600) {
          return SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverList.separated(
              itemCount: lessons.length,
              separatorBuilder: (context, i) => const SizedBox(height: 8),
              itemBuilder: (context, i) => LessonCard(lesson: lessons[i]),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 170,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => LessonCard(lesson: lessons[i]),
              childCount: lessons.length,
            ),
          ),
        );
      },
    );
  }
}

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final done = context.select((LessonsNotifier n) => n.isCompleted(lesson.id));
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LessonScreen(lessonId: lesson.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      lesson.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    done ? Icons.check_circle : Icons.circle_outlined,
                    color: done ? theme.colorScheme.primary : null,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                lesson.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text('${lesson.minutes} min · ${lesson.level.name}'),
            ],
          ),
        ),
      ),
    );
  }
}

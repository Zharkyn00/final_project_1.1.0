import 'package:finwise/app/app.dart';
import 'package:finwise/app/dependencies.dart';
import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/core/storage/key_value_store.dart';
import 'package:finwise/features/lessons/data/asset_lessons_repository.dart';
import 'package:finwise/features/lessons/data/fake_lessons_repository.dart';
import 'package:finwise/features/lessons/domain/lesson.dart';
import 'package:finwise/features/lessons/presentation/lessons_notifier.dart';
import 'package:finwise/features/lessons/presentation/lessons_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('markCompleted updates progress and the filter works in the model', () async {
    final notifier = LessonsNotifier(FakeLessonsRepository(FakeNetwork()));
    await notifier.load();
    expect(notifier.progress, 0);

    await notifier.markCompleted('budget-50-30-20');
    expect(notifier.completedCount, 1);
    expect(notifier.progress, 0.5);

    notifier.setLevel(LessonLevel.intermediate);
    expect(notifier.visible.map((l) => l.id), ['compound-interest']);
    expect(notifier.totalCount, 2);
  });

  test('the bundled lessons.json parses and every answer index is valid', () async {
    final repo = AssetLessonsRepository(rootBundle, MemoryKeyValueStore());
    final lessons = await repo.fetchAll();
    expect(lessons.length, greaterThanOrEqualTo(8));
    for (final lesson in lessons) {
      for (final q in lesson.quiz) {
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
      }
    }
  });

  test('progress survives a restart (stored in preferences)', () async {
    final store = MemoryKeyValueStore();
    await AssetLessonsRepository(rootBundle, store).markCompleted('scams');
    final again = AssetLessonsRepository(rootBundle, store);
    expect(await again.completedIds(), {'scams'});
  });

  testWidgets('the list shows progress and a level chip filters it', (tester) async {
    final deps = AppDependencies.inMemory();
    await tester.pumpWidget(
      AppProviders(deps: deps, child: const MaterialApp(home: LessonsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 of 2 lessons done'), findsOneWidget);
    expect(find.text('The 50/30/20 budget'), findsOneWidget);

    await tester.tap(find.byKey(const Key('chip-intermediate')));
    await tester.pumpAndSettle();
    expect(find.text('The 50/30/20 budget'), findsNothing);
    expect(find.text('Compound interest'), findsOneWidget);
  });
}

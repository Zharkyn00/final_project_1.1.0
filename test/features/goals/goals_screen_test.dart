import 'package:finwise/app/app.dart';
import 'package:finwise/app/dependencies.dart';
import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/features/goals/presentation/goals_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stubs.dart';

Future<void> pumpGoals(WidgetTester tester, AppDependencies deps) async {
  await tester.pumpWidget(
    AppProviders(deps: deps, child: const MaterialApp(home: GoalsScreen())),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('503: shows the status and Retry loads the list', (tester) async {
    final repo = FailingGoalsRepository(const ServerException(503), goals: makeGoals(3));
    await pumpGoals(tester, AppDependencies.inMemory(goals: repo));

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Goal 1'), findsOneWidget);
    expect(find.textContaining('503'), findsNothing);
  });

  testWidgets('empty list offers to create the first goal', (tester) async {
    await pumpGoals(tester, AppDependencies.inMemory(goals: FailingGoalsRepository(null)));
    expect(find.text('No goals yet'), findsOneWidget);
    expect(find.text('Create your first goal'), findsOneWidget);
  });

  testWidgets('phone: delete asks first and Cancel keeps the goal', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final deps = AppDependencies.inMemory(goals: FailingGoalsRepository(null, goals: makeGoals(1)));
    await pumpGoals(tester, deps);
    await tester.tap(find.text('Goal 1'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('goal-delete')));
    await tester.tap(find.byKey(const Key('goal-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete "Goal 1"?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(deps.goals.byId('1'), isNotNull);
  });
}

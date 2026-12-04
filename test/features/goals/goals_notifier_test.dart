import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';
import 'package:finwise/features/goals/presentation/goals_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stubs.dart';

void main() {
  test('load shows the first page; loadMore appends until a short page', () async {
    final notifier = GoalsNotifier(FailingGoalsRepository(null, goals: makeGoals(14)));
    await notifier.load();
    expect(notifier.items.length, 10);
    expect(notifier.hasMore, isTrue);
    await notifier.loadMore();
    expect(notifier.items.length, 14);
    expect(notifier.hasMore, isFalse);
    expect(notifier.completedCount, 7);
  });

  test('a 503 on load is a Failure state with the status', () async {
    final notifier = GoalsNotifier(FailingGoalsRepository(const ServerException(503)));
    await notifier.load();
    final state = notifier.state;
    expect(state, isA<Failure<List<SavingsGoal>>>());
    expect(((state as Failure<List<SavingsGoal>>).error as ServerException).statusCode, 503);
  });

  test('an empty server list is the Empty state', () async {
    final notifier = GoalsNotifier(FailingGoalsRepository(null));
    await notifier.load();
    expect(notifier.state, isA<Empty<List<SavingsGoal>>>());
  });

  test('delete removes the goal; a failed delete keeps it and returns the error', () async {
    final repo = FailingGoalsRepository(null, goals: makeGoals(3));
    final notifier = GoalsNotifier(repo);
    await notifier.load();

    expect(await notifier.delete('1'), isNull);
    expect(notifier.byId('1'), isNull);

    repo.error = const NoConnectionException();
    final error = await notifier.delete('2');
    expect(error, isA<NoConnectionException>());
    expect(notifier.byId('2'), isNotNull);
    expect(notifier.isBusy, isFalse);
  });

  test('addMoney updates the saved amount in the list', () async {
    final notifier = GoalsNotifier(FailingGoalsRepository(null, goals: makeGoals(1)));
    await notifier.load();
    final (goal, error) = await notifier.addMoney('1', 50);
    expect(error, isNull);
    expect(goal?.savedAmount, 150);
    expect(notifier.byId('1')?.savedAmount, 150);
  });

  test('refreshOne on a 404 removes the goal from the list', () async {
    final repo = FailingGoalsRepository(null, goals: makeGoals(2));
    final notifier = GoalsNotifier(repo);
    await notifier.load();
    repo.error = const NotFoundException();
    final error = await notifier.refreshOne('1');
    expect(error, isA<NotFoundException>());
    expect(notifier.byId('1'), isNull);
  });
}

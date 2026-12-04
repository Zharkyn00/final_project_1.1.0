import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/features/goals/domain/goal_in_base.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stubs.dart';

void main() {
  group('SavingsGoal.fromJson', () {
    test('reads MockAPI JSON with numbers as strings and nullable fields', () {
      final goal = SavingsGoal.fromJson({
        'id': '7',
        'title': 'Laptop',
        'targetAmount': '900',
        'savedAmount': 300,
        'currency': 'usd',
        'deadline': null,
        'note': '',
      });
      expect(goal.id, '7');
      expect(goal.targetAmount, 900);
      expect(goal.currency, 'USD');
      expect(goal.deadline, isNull);
      expect(goal.note, isNull);
      expect(goal.remaining, 600);
    });

    test('a missing required field throws BadResponseException naming it', () {
      expect(
        () => SavingsGoal.fromJson({'id': '1', 'title': 'x', 'currency': 'KZT', 'savedAmount': 0}),
        throwsA(isA<BadResponseException>().having((e) => e.field, 'field', 'targetAmount')),
      );
    });

    test('toJson round-trips and leaves out the id of a new goal', () {
      final goal = SavingsGoal(
        id: '',
        title: 'Trip',
        targetAmount: 100,
        savedAmount: 10,
        currency: 'EUR',
        deadline: DateTime.utc(2027, 1, 1),
      );
      final json = goal.toJson();
      expect(json.containsKey('id'), isFalse);
      final back = SavingsGoal.fromJson({...json, 'id': '5'});
      expect(back.deadline, DateTime.utc(2027, 1, 1));
      expect(back.title, 'Trip');
    });
  });

  group('GoalInBase (join of goals and rates)', () {
    test('converts what is left into the base currency', () {
      const goal = SavingsGoal(id: '1', title: 'Laptop', targetAmount: 900, savedAmount: 300, currency: 'USD');
      final joined = GoalInBase.compose(goal, testSnapshot(), 'KZT');
      // 600 USD left; 1 KZT = 0.002 USD -> 300 000 KZT.
      expect(joined.remainingInBase, closeTo(300000, 0.001));
      expect(joined.isConverted, isTrue);
    });

    test('without rates only base-currency goals convert; the summary counts the rest', () {
      const usd = SavingsGoal(id: '1', title: 'a', targetAmount: 10, savedAmount: 0, currency: 'USD');
      const kzt = SavingsGoal(id: '2', title: 'b', targetAmount: 5000, savedAmount: 1000, currency: 'KZT');
      final summary = GoalsSummary.of([usd, kzt], null, 'KZT');
      expect(summary.remainingInBase, 4000);
      expect(summary.unconverted, 1);
      expect(summary.total, 2);
    });
  });

  group('GoalValidators.saved depends on the target', () {
    test('saved typed first, then a smaller target: error appears', () {
      expect(GoalValidators.saved('500', ''), isNull);
      expect(GoalValidators.saved('500', '300'), 'Cannot be more than the target');
    });

    test('target typed first, then a bigger saved: error appears', () {
      expect(GoalValidators.target('300'), isNull);
      expect(GoalValidators.saved('500', '300'), 'Cannot be more than the target');
      expect(GoalValidators.saved('300', '300'), isNull);
    });
  });
}

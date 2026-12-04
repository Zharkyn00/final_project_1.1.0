import 'package:finwise/features/goals/domain/savings_goal.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';

/// The join of the two resources: a goal (collection) priced with the
/// exchange rates (catalogue) in the user's base currency.
class GoalInBase {
  const GoalInBase({
    required this.goal,
    required this.baseCurrency,
    this.targetInBase,
    this.remainingInBase,
  });

  factory GoalInBase.compose(
    SavingsGoal goal,
    RatesSnapshot? rates,
    String baseCurrency,
  ) {
    if (goal.currency == baseCurrency) {
      return GoalInBase(
        goal: goal,
        baseCurrency: baseCurrency,
        targetInBase: goal.targetAmount,
        remainingInBase: goal.remaining,
      );
    }
    return GoalInBase(
      goal: goal,
      baseCurrency: baseCurrency,
      targetInBase: rates?.convert(
        goal.targetAmount,
        from: goal.currency,
        to: baseCurrency,
      ),
      remainingInBase: rates?.convert(
        goal.remaining,
        from: goal.currency,
        to: baseCurrency,
      ),
    );
  }

  final SavingsGoal goal;
  final String baseCurrency;
  final double? targetInBase;
  final double? remainingInBase;

  bool get isConverted => remainingInBase != null;
}

/// The header above the goals list.
class GoalsSummary {
  const GoalsSummary({
    required this.total,
    required this.completed,
    required this.remainingInBase,
    required this.unconverted,
    required this.baseCurrency,
  });

  factory GoalsSummary.of(
    List<SavingsGoal> goals,
    RatesSnapshot? rates,
    String baseCurrency,
  ) {
    var remaining = 0.0;
    var unconverted = 0;
    for (final goal in goals) {
      final joined = GoalInBase.compose(goal, rates, baseCurrency);
      final value = joined.remainingInBase;
      if (value == null) {
        unconverted++;
      } else {
        remaining += value;
      }
    }
    return GoalsSummary(
      total: goals.length,
      completed: goals.where((g) => g.isCompleted).length,
      remainingInBase: remaining,
      unconverted: unconverted,
      baseCurrency: baseCurrency,
    );
  }

  final int total;
  final int completed;
  final double remainingInBase;
  final int unconverted;
  final String baseCurrency;
}

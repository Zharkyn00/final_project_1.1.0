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


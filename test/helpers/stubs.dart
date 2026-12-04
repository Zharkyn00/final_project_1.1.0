import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/features/goals/domain/goals_repository.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';
import 'package:finwise/features/rates/domain/rates_repository.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';

/// A goals repository that fails with [error] until it is cleared.
class FailingGoalsRepository implements GoalsRepository {
  FailingGoalsRepository(this.error, {this.goals = const []});

  ApiException? error;
  final List<SavingsGoal> goals;
  int calls = 0;

  Future<void> _maybeFail() async {
    calls++;
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<List<SavingsGoal>> fetchPage({required int page, required int limit}) async {
    await _maybeFail();
    final start = (page - 1) * limit;
    if (start >= goals.length) return const [];
    final end = start + limit > goals.length ? goals.length : start + limit;
    return goals.sublist(start, end);
  }

  @override
  Future<SavingsGoal> fetchById(String id) async {
    await _maybeFail();
    return goals.firstWhere((g) => g.id == id, orElse: () => throw const NotFoundException());
  }

  @override
  Future<SavingsGoal> create(SavingsGoal draft) async {
    await _maybeFail();
    return draft.copyWith(id: 'new');
  }

  @override
  Future<SavingsGoal> update(SavingsGoal goal) async {
    await _maybeFail();
    return goal;
  }

  @override
  Future<void> delete(String id) => _maybeFail();
}

class FailingRatesRepository implements RatesRepository {
  FailingRatesRepository(this.error);

  ApiException? error;

  @override
  Future<RatesSnapshot> fetchLatest(String base) async {
    final e = error;
    if (e != null) throw e;
    return testSnapshot(base: base);
  }
}

RatesSnapshot testSnapshot({String base = 'KZT'}) => RatesSnapshot(
      base: base,
      updatedAt: DateTime.utc(2026, 12, 1),
      rates: const {'KZT': 1.0, 'USD': 0.002, 'EUR': 0.0016},
    );

List<SavingsGoal> makeGoals(int n) => [
      for (var i = 1; i <= n; i++)
        SavingsGoal(
          id: '$i',
          title: 'Goal $i',
          targetAmount: 1000,
          savedAmount: i.isEven ? 1000 : 100,
          currency: 'KZT',
        ),
    ];

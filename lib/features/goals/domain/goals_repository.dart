import 'package:finwise/features/goals/domain/savings_goal.dart';

abstract interface class GoalsRepository {
  /// [page] starts at 1. A short page means there are no more.
  Future<List<SavingsGoal>> fetchPage({required int page, required int limit});

  Future<SavingsGoal> fetchById(String id);

  Future<SavingsGoal> create(SavingsGoal draft);

  Future<SavingsGoal> update(SavingsGoal goal);

  Future<void> delete(String id);
}

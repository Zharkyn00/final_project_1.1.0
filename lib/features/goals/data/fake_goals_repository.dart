import 'dart:math' as math;

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/features/goals/domain/goals_repository.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';

/// In-memory CRUD with the same paging contract as MockAPI.
class FakeGoalsRepository implements GoalsRepository {
  FakeGoalsRepository(this._network, {List<SavingsGoal>? seed})
      : _goals = List.of(seed ?? seedGoals);

  final FakeNetwork _network;
  final List<SavingsGoal> _goals;
  int _nextId = 100;

  static final List<SavingsGoal> seedGoals = [
    SavingsGoal(id: '1', title: 'Emergency fund', targetAmount: 300000, savedAmount: 120000, currency: 'KZT', deadline: DateTime(2027, 6, 1), note: 'Three months of dorm + food'),
    SavingsGoal(id: '2', title: 'New laptop', targetAmount: 900, savedAmount: 350, currency: 'USD', deadline: DateTime(2027, 8, 20)),
    const SavingsGoal(id: '3', title: 'Winter jacket', targetAmount: 45000, savedAmount: 45000, currency: 'KZT'),
    SavingsGoal(id: '4', title: 'Summer trip to Turkey', targetAmount: 1200, savedAmount: 200, currency: 'EUR', deadline: DateTime(2027, 7, 1), note: 'Flights + 5 nights'),
    const SavingsGoal(id: '5', title: 'English course', targetAmount: 120000, savedAmount: 30000, currency: 'KZT'),
    const SavingsGoal(id: '6', title: 'Headphones', targetAmount: 150, savedAmount: 90, currency: 'USD'),
    SavingsGoal(id: '7', title: 'Mom\'s birthday gift', targetAmount: 40000, savedAmount: 10000, currency: 'KZT', deadline: DateTime(2027, 3, 8)),
    const SavingsGoal(id: '8', title: 'Gym membership', targetAmount: 60000, savedAmount: 0, currency: 'KZT'),
    const SavingsGoal(id: '9', title: 'Bike', targetAmount: 25000, savedAmount: 5000, currency: 'RUB'),
    SavingsGoal(id: '10', title: 'Driving lessons', targetAmount: 250000, savedAmount: 50000, currency: 'KZT', deadline: DateTime(2027, 9, 1)),
    const SavingsGoal(id: '11', title: 'Concert tickets', targetAmount: 35000, savedAmount: 35000, currency: 'KZT'),
    const SavingsGoal(id: '12', title: 'Books for next semester', targetAmount: 20000, savedAmount: 4000, currency: 'KZT'),
    const SavingsGoal(id: '13', title: 'Phone screen repair', targetAmount: 80, savedAmount: 20, currency: 'USD'),
    const SavingsGoal(id: '14', title: 'Dorm deposit', targetAmount: 50000, savedAmount: 15000, currency: 'KZT', note: 'Due before September'),
  ];

  @override
  Future<List<SavingsGoal>> fetchPage({
    required int page,
    required int limit,
  }) async {
    await _network.roundTrip();
    final start = (page - 1) * limit;
    if (start >= _goals.length) return const [];
    return List.unmodifiable(
      _goals.sublist(start, math.min(start + limit, _goals.length)),
    );
  }

  @override
  Future<SavingsGoal> fetchById(String id) async {
    await _network.roundTrip();
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    throw const NotFoundException();
  }

  @override
  Future<SavingsGoal> create(SavingsGoal draft) async {
    await _network.roundTrip();
    final created = draft.copyWith(id: '${_nextId++}');
    _goals.insert(0, created);
    return created;
  }

  @override
  Future<SavingsGoal> update(SavingsGoal goal) async {
    await _network.roundTrip();
    final index = _goals.indexWhere((g) => g.id == goal.id);
    if (index < 0) throw const NotFoundException();
    _goals[index] = goal;
    return goal;
  }

  @override
  Future<void> delete(String id) async {
    await _network.roundTrip();
    final index = _goals.indexWhere((g) => g.id == id);
    if (index < 0) throw const NotFoundException();
    _goals.removeAt(index);
  }
}

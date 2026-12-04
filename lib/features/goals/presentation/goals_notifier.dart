import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/features/goals/domain/goals_repository.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';

/// Owns the paged list of goals and every write to it. It lives above the
/// screens (provided at the app root), so a request that is in flight when
/// the user leaves a screen still lands — and [_notify] never fires after
/// dispose.
class GoalsNotifier extends ChangeNotifier {
  GoalsNotifier(this._repository, {this.pageSize = 10});

  final GoalsRepository _repository;
  final int pageSize;

  ViewState<List<SavingsGoal>> _state = const Loading();
  List<SavingsGoal> _items = [];
  int _page = 0;
  bool _hasMore = true;
  bool _loadingMore = false;
  ApiException? _loadMoreError;
  bool _busy = false;
  bool _started = false;
  int _generation = 0;
  bool _disposed = false;

  ViewState<List<SavingsGoal>> get state => _state;
  List<SavingsGoal> get items => List.unmodifiable(_items);
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _loadingMore;
  ApiException? get loadMoreError => _loadMoreError;

  /// True while a create/update/delete is in flight: buttons disable.
  bool get isBusy => _busy;

  /// Derived values for the header.
  int get completedCount => _items.where((g) => g.isCompleted).length;

  SavingsGoal? byId(String id) {
    for (final goal in _items) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  void ensureLoaded() {
    if (_started) return;
    _started = true;
    scheduleMicrotask(load);
  }

  /// Forget everything (after sign-out) so the next user starts clean.
  void reset() {
    _generation++;
    _items = [];
    _page = 0;
    _hasMore = true;
    _loadingMore = false;
    _loadMoreError = null;
    _started = false;
    _state = const Loading();
    _notify();
  }

  Future<void> load() async {
    _started = true;
    final generation = ++_generation;
    _state = const Loading();
    _loadMoreError = null;
    _notify();
    try {
      final first = await _repository.fetchPage(page: 1, limit: pageSize);
      if (generation != _generation) return;
      _items = List.of(first);
      _page = 1;
      _hasMore = first.length == pageSize;
      _sync();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _state = Failure(error);
    }
    _notify();
  }

  /// The next page, appended. Errors stay below the list with a Retry.
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || _state is! Ready<List<SavingsGoal>>) {
      return;
    }
    final generation = _generation;
    _loadingMore = true;
    _loadMoreError = null;
    _notify();
    try {
      final next = await _repository.fetchPage(
        page: _page + 1,
        limit: pageSize,
      );
      if (generation != _generation) return;
      final known = _items.map((g) => g.id).toSet();
      _items.addAll(next.where((g) => !known.contains(g.id)));
      _page++;
      _hasMore = next.length == pageSize;
      _sync();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _loadMoreError = error;
    } finally {
      if (generation == _generation) _loadingMore = false;
    }
    _notify();
  }

  /// Re-reads one goal. A 404 removes it from the list.
  Future<ApiException?> refreshOne(String id) async {
    try {
      final fresh = await _repository.fetchById(id);
      _replace(fresh);
      return null;
    } on NotFoundException catch (error) {
      _items.removeWhere((g) => g.id == id);
      _sync();
      _notify();
      return error;
    } on ApiException catch (error) {
      return error;
    }
  }

  /// Creates when [goal] has no id, updates otherwise. Never throws: the
  /// result is (saved goal, null) or (null, error) for the screen to show.
  Future<(SavingsGoal?, ApiException?)> save(SavingsGoal goal) =>
      _write(() async {
        if (goal.isNew) {
          final created = await _repository.create(goal);
          _items.insert(0, created);
          _sync();
          return created;
        }
        final updated = await _repository.update(goal);
        _replace(updated);
        return updated;
      });

  Future<(SavingsGoal?, ApiException?)> addMoney(String id, double amount) {
    final goal = byId(id);
    if (goal == null) {
      return Future.value((null, const NotFoundException()));
    }
    return save(goal.copyWith(savedAmount: goal.savedAmount + amount));
  }

  Future<ApiException?> delete(String id) async {
    final (_, error) = await _write(() async {
      await _repository.delete(id);
      _items.removeWhere((g) => g.id == id);
      _sync();
      return null;
    });
    return error;
  }

  Future<(SavingsGoal?, ApiException?)> _write(
    Future<SavingsGoal?> Function() action,
  ) async {
    if (_busy) return (null, null);
    _busy = true;
    _notify();
    try {
      return (await action(), null);
    } on ApiException catch (error) {
      return (null, error);
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _replace(SavingsGoal goal) {
    final index = _items.indexWhere((g) => g.id == goal.id);
    if (index < 0) return;
    _items[index] = goal;
    _sync();
    _notify();
  }

  void _sync() {
    _state = _items.isEmpty ? const Empty() : Ready(List.unmodifiable(_items));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

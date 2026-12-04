import 'package:finwise/core/api/api_client.dart';
import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/json.dart';
import 'package:finwise/features/goals/domain/goals_repository.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';

/// MockAPI resource `/goals`. MockAPI pages with ?page=&limit=.
class HttpGoalsRepository implements GoalsRepository {
  HttpGoalsRepository(this._api);

  final ApiClient _api;
  static const _path = '/goals';

  @override
  Future<List<SavingsGoal>> fetchPage({
    required int page,
    required int limit,
  }) async {
    try {
      final json = await _api.get(
        _path,
        query: {
          'page': '$page',
          'limit': '$limit',
          'sortBy': 'createdAt',
          'order': 'desc',
        },
      );
      return [
        for (final item in asJsonList(json))
          SavingsGoal.fromJson(asJsonMap(item, 'goal')),
      ];
    } on NotFoundException {
      // MockAPI answers 404 instead of [] for an empty resource or a page
      // past the end; for a list that simply means "no more items".
      return const [];
    }
  }

  @override
  Future<SavingsGoal> fetchById(String id) async =>
      SavingsGoal.fromJson(asJsonMap(await _api.get('$_path/$id')));

  @override
  Future<SavingsGoal> create(SavingsGoal draft) async {
    final body = {
      ...draft.toJson(),
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    return SavingsGoal.fromJson(asJsonMap(await _api.post(_path, body)));
  }

  @override
  Future<SavingsGoal> update(SavingsGoal goal) async => SavingsGoal.fromJson(
        asJsonMap(await _api.put('$_path/${goal.id}', goal.toJson())),
      );

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_path/$id');
  }
}

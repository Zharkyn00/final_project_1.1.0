import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/json.dart';
import 'package:finwise/core/storage/key_value_store.dart';
import 'package:finwise/features/lessons/domain/lesson.dart';
import 'package:finwise/features/lessons/domain/lessons_repository.dart';

/// Lessons ship with the app (they work on the first launch, offline);
/// progress is a list of ids in preferences.
class AssetLessonsRepository implements LessonsRepository {
  AssetLessonsRepository(this._bundle, this._store);

  final AssetBundle _bundle;
  final KeyValueStore _store;

  static const assetPath = 'assets/lessons/lessons.json';
  static const _progressKey = 'lessons.completed';

  @override
  Future<List<Lesson>> fetchAll() async {
    try {
      final text = await _bundle.loadString(assetPath);
      return [
        for (final item in asJsonList(jsonDecode(text)))
          Lesson.fromJson(asJsonMap(item, 'lesson')),
      ];
    } on FormatException {
      throw const BadResponseException('lessons.json');
    }
  }

  @override
  Future<Set<String>> completedIds() async =>
      (_store.getStringList(_progressKey) ?? const <String>[]).toSet();

  @override
  Future<void> markCompleted(String id) async {
    final ids = await completedIds();
    if (ids.add(id)) await _store.setStringList(_progressKey, ids.toList());
  }

  @override
  Future<void> resetProgress() => _store.remove(_progressKey);
}

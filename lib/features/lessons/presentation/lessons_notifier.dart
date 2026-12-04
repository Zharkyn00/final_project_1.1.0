import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/features/lessons/domain/lesson.dart';
import 'package:finwise/features/lessons/domain/lessons_repository.dart';

class LessonsNotifier extends ChangeNotifier {
  LessonsNotifier(this._repository);

  final LessonsRepository _repository;

  ViewState<List<Lesson>> _state = const Loading();
  Set<String> _completed = {};
  LessonLevel? _level;
  bool _started = false;
  bool _disposed = false;

  ViewState<List<Lesson>> get state => _state;
  LessonLevel? get level => _level;
  bool isCompleted(String id) => _completed.contains(id);

  List<Lesson> get _all => switch (_state) {
        Ready(:final data) => data,
        _ => const [],
      };

  /// After the chip filter.
  List<Lesson> get visible => filterLessons(_all, _level);

  int get totalCount => _all.length;

  int get completedCount => _all.where((l) => _completed.contains(l.id)).length;

  double get progress => _all.isEmpty ? 0.0 : completedCount / _all.length;

  Lesson? byId(String id) {
    for (final lesson in _all) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  void ensureLoaded() {
    if (_started) return;
    _started = true;
    scheduleMicrotask(load);
  }

  Future<void> load() async {
    _started = true;
    _state = const Loading();
    _notify();
    try {
      final lessons = await _repository.fetchAll();
      _completed = await _repository.completedIds();
      _state = lessons.isEmpty ? const Empty() : Ready(List.unmodifiable(lessons));
    } on ApiException catch (error) {
      _state = Failure(error);
    }
    _notify();
  }

  void setLevel(LessonLevel? level) {
    if (level == _level) return;
    _level = level;
    _notify();
  }

  Future<void> markCompleted(String id) async {
    if (_completed.contains(id)) return;
    _completed = {..._completed, id};
    _notify();
    await _repository.markCompleted(id);
  }

  Future<void> resetProgress() async {
    _completed = {};
    _notify();
    await _repository.resetProgress();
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

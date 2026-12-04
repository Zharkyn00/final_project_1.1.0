import 'package:finwise/features/lessons/domain/lesson.dart';

abstract interface class LessonsRepository {
  Future<List<Lesson>> fetchAll();
  Future<Set<String>> completedIds();
  Future<void> markCompleted(String id);
  Future<void> resetProgress();
}

import 'package:finwise/core/api/json.dart';

enum LessonLevel { beginner, intermediate }

class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, Object?> json) => QuizQuestion(
        question: readString(json, 'question'),
        options: [
          for (final o in asJsonList(json['options'], 'options'))
            if (o is String) o,
        ],
        correctIndex: readInt(json, 'correctIndex'),
        explanation: readString(json, 'explanation'),
      );

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  bool isCorrect(int? answer) => answer == correctIndex;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.minutes,
    required this.level,
    required this.paragraphs,
    required this.quiz,
  });

  factory Lesson.fromJson(Map<String, Object?> json) {
    final levelName = readString(json, 'level');
    return Lesson(
      id: readString(json, 'id'),
      title: readString(json, 'title'),
      summary: readString(json, 'summary'),
      minutes: readInt(json, 'minutes'),
      level: LessonLevel.values.firstWhere(
        (l) => l.name == levelName,
        orElse: () => LessonLevel.beginner,
      ),
      paragraphs: [
        for (final p in asJsonList(json['paragraphs'], 'paragraphs'))
          if (p is String) p,
      ],
      quiz: [
        for (final q in asJsonList(json['quiz'], 'quiz'))
          QuizQuestion.fromJson(asJsonMap(q, 'quiz')),
      ],
    );
  }

  final String id;
  final String title;
  final String summary;
  final int minutes;
  final LessonLevel level;
  final List<String> paragraphs;
  final List<QuizQuestion> quiz;

  /// True when every question has the right answer.
  bool passes(Map<int, int> answers) {
    for (var i = 0; i < quiz.length; i++) {
      if (!quiz[i].isCorrect(answers[i])) return false;
    }
    return true;
  }
}

/// The chip filter, applied in the model; the source list is not touched.
List<Lesson> filterLessons(List<Lesson> all, LessonLevel? level) =>
    level == null ? all : all.where((l) => l.level == level).toList();

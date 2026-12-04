import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/features/lessons/domain/lesson.dart';
import 'package:finwise/features/lessons/domain/lessons_repository.dart';

class FakeLessonsRepository implements LessonsRepository {
  FakeLessonsRepository(this._network, {List<Lesson>? lessons})
      : _lessons = lessons ?? sample;

  final FakeNetwork _network;
  final List<Lesson> _lessons;
  final Set<String> _done = {};

  static const sample = [
    Lesson(
      id: 'budget-50-30-20',
      title: 'The 50/30/20 budget',
      summary: 'Split income into needs, wants and savings.',
      minutes: 4,
      level: LessonLevel.beginner,
      paragraphs: ['Needs 50%, wants 30%, savings 20%.'],
      quiz: [
        QuizQuestion(
          question: 'Which part goes to savings?',
          options: ['50%', '30%', '20%'],
          correctIndex: 2,
          explanation: 'Twenty percent is saved first.',
        ),
      ],
    ),
    Lesson(
      id: 'compound-interest',
      title: 'Compound interest',
      summary: 'Interest that earns interest.',
      minutes: 5,
      level: LessonLevel.intermediate,
      paragraphs: ['Money grows faster when interest is reinvested.'],
      quiz: [
        QuizQuestion(
          question: 'Rule of 72 at 12% a year doubles money in about…',
          options: ['6 years', '12 years', '72 years'],
          correctIndex: 0,
          explanation: '72 / 12 = 6.',
        ),
      ],
    ),
  ];

  @override
  Future<List<Lesson>> fetchAll() async {
    await _network.roundTrip();
    return _lessons;
  }

  @override
  Future<Set<String>> completedIds() async => Set.of(_done);

  @override
  Future<void> markCompleted(String id) async {
    _done.add(id);
  }

  @override
  Future<void> resetProgress() async {
    _done.clear();
  }
}

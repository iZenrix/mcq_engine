import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('QuizRandomizer', () {
    const QuizRandomizer randomizer = QuizRandomizer();

    final Quiz quiz = Quiz(
      id: 'quiz_1',
      title: 'Sample Quiz',
      questions: <Question>[
        Question(
          id: 'q1',
          type: QuestionType.singleChoice,
          text: '2 + 2 = ?',
          options: <OptionItem>[
            const OptionItem(id: 'a', text: '3'),
            const OptionItem(id: 'b', text: '4'),
            const OptionItem(id: 'c', text: '5'),
          ],
          correctOptionIds: <String>{'b'},
        ),
        Question(
          id: 'q2',
          type: QuestionType.multipleChoice,
          text: 'Select prime numbers',
          options: <OptionItem>[
            const OptionItem(id: 'a', text: '2'),
            const OptionItem(id: 'b', text: '3'),
            const OptionItem(id: 'c', text: '4'),
          ],
          correctOptionIds: <String>{'a', 'b'},
        ),
      ],
    );

    test('returns original quiz when shuffle is disabled', () {
      const QuizConfig config = QuizConfig();

      final Quiz result = randomizer.randomize(
        quiz: quiz,
        config: config,
      );

      expect(result, quiz);
    });

    test('shuffles deterministically with same seed', () {
      const QuizConfig config = QuizConfig(
        shuffleQuestions: true,
        shuffleOptions: true,
        seed: 123,
      );

      final Quiz resultA = randomizer.randomize(
        quiz: quiz,
        config: config,
      );

      final Quiz resultB = randomizer.randomize(
        quiz: quiz,
        config: config,
      );

      expect(resultA, resultB);
    });

    test('preserves correct option ids after option shuffle', () {
      const QuizConfig config = QuizConfig(
        shuffleOptions: true,
        seed: 99,
      );

      final Quiz result = randomizer.randomize(
        quiz: quiz,
        config: config,
      );

      final Question q1 =
          result.questions.firstWhere((Question q) => q.id == 'q1');
      expect(q1.correctOptionIds, <String>{'b'});
    });

    test('shuffled quiz still evaluates correctly by option id', () {
      const QuizConfig config = QuizConfig(
        shuffleOptions: true,
        seed: 99,
      );

      final Quiz randomized = randomizer.randomize(
        quiz: quiz,
        config: config,
      );

      const QuizEvaluator evaluator = QuizEvaluator();
      final EvaluationResult result = evaluator.evaluate(
        quiz: randomized,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
          UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'a', 'b'}),
        ],
      );

      expect(result.correctCount, 2);
      expect(result.totalScore, 2);
    });
  });
}

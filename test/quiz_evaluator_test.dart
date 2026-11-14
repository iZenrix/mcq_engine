import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('QuizEvaluator', () {
    const QuizEvaluator evaluator = QuizEvaluator();

    final Quiz quiz = Quiz(
      id: 'quiz_1',
      title: 'Sample Quiz',
      passingPercentage: 70,
      questions: <Question>[
        Question(
          id: 'q1',
          type: QuestionType.singleChoice,
          text: '2 + 2 = ?',
          options: <OptionItem>[
            const OptionItem(id: 'a', text: '3'),
            const OptionItem(id: 'b', text: '4'),
          ],
          correctOptionIds: <String>{'b'},
          points: 1,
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
          points: 2,
        ),
      ],
    );

    test('evaluates exact match correctly with weighted points', () {
      final EvaluationResult result = evaluator.evaluate(
        quiz: quiz,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
          UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'a', 'b'}),
        ],
      );

      expect(result.totalQuestions, 2);
      expect(result.answeredCount, 2);
      expect(result.unansweredCount, 0);
      expect(result.correctCount, 2);
      expect(result.wrongCount, 0);
      expect(result.totalScore, 3);
      expect(result.maxScore, 3);
      expect(result.percentage, 100);
      expect(result.passed, isTrue);
      expect(result.passingPercentage, 70);
    });

    test('marks unanswered questions correctly', () {
      final EvaluationResult result = evaluator.evaluate(
        quiz: quiz,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
        ],
      );

      expect(result.totalQuestions, 2);
      expect(result.answeredCount, 1);
      expect(result.unansweredCount, 1);
      expect(result.correctCount, 1);
      expect(result.wrongCount, 0);
      expect(result.totalScore, 1);
      expect(result.maxScore, 3);
      expect(result.passed, isFalse);
    });

    test('marks wrong answers correctly in exact match mode', () {
      final EvaluationResult result = evaluator.evaluate(
        quiz: quiz,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'a'}),
          UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'a'}),
        ],
      );

      expect(result.correctCount, 0);
      expect(result.wrongCount, 2);
      expect(result.totalScore, 0);
      expect(result.maxScore, 3);
    });

    test('supports partial credit scoring mode with weights', () {
      final EvaluationResult result = evaluator.evaluate(
        quiz: quiz,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
          UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'a'}),
        ],
        scoringMode: ScoringMode.partialCredit,
      );

      expect(result.correctCount, 1);
      expect(result.totalScore, greaterThan(1));
      expect(result.totalScore, lessThan(3));
      expect(result.maxScore, 3);
    });

    test('supports negative marking scoring mode', () {
      final EvaluationResult result = evaluator.evaluate(
        quiz: quiz,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
          UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'c'}),
        ],
        scoringMode: ScoringMode.negativeMarking,
      );

      expect(result.correctCount, 1);
      expect(result.wrongCount, 1);
      expect(result.totalScore, -1);
      expect(result.maxScore, 3);
    });

    test('soft validation continues and reports issues', () {
      const QuizEvaluator softEvaluator = QuizEvaluator(
        validationMode: ValidationMode.soft,
      );

      final Quiz invalidQuiz = Quiz(
        questions: <Question>[
          Question(
            id: '',
            type: QuestionType.singleChoice,
            text: '',
            options: <OptionItem>[const OptionItem(id: 'a', text: 'Only one')],
            correctOptionIds: <String>{'missing'},
          ),
        ],
      );

      final EvaluationResult result = softEvaluator.evaluate(
        quiz: invalidQuiz,
        answers: const <UserAnswer>[],
      );

      expect(result.validationIssues, isNotEmpty);
      expect(result.totalQuestions, 1);
    });

    test('throws when quiz is invalid and validation is strict', () {
      final Quiz invalidQuiz = Quiz(
        questions: <Question>[
          Question(
            id: '',
            type: QuestionType.singleChoice,
            text: '',
            options: <OptionItem>[const OptionItem(id: 'a', text: 'Only one')],
            correctOptionIds: <String>{'missing'},
          ),
        ],
      );

      expect(
        () => evaluator.evaluate(
          quiz: invalidQuiz,
          answers: const <UserAnswer>[],
        ),
        throwsA(isA<QuizFormatException>()),
      );
    });

    test('passingPercentage override wins over quiz value', () {
      final EvaluationResult result = evaluator.evaluate(
        quiz: quiz,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
        ],
        passingPercentage: 20,
      );

      expect(result.percentage, closeTo(33.333, 0.01));
      expect(result.passed, isTrue);
      expect(result.passingPercentage, 20);
    });
  });
}

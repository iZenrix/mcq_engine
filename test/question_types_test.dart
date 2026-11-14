import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('QuestionType.trueFalse', () {
    final Question question = Question(
      id: 'q_tf',
      type: QuestionType.trueFalse,
      text: 'Dart is null-safe by default.',
      options: const <OptionItem>[
        OptionItem(id: 't', text: 'True'),
        OptionItem(id: 'f', text: 'False'),
      ],
      correctOptionIds: <String>{'t'},
    );

    test('evaluates true/false answers', () {
      const QuizEvaluator evaluator = QuizEvaluator();
      final EvaluationResult result = evaluator.evaluate(
        quiz: Quiz(questions: <Question>[question]),
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q_tf', selectedOptionIds: <String>{'t'}),
        ],
      );

      expect(result.correctCount, 1);
      expect(result.totalScore, 1);
    });

    test('validates true/false shape', () {
      final List<QuizValidationIssue> issues = const QuizValidator().validate(
        Quiz(
          questions: <Question>[
            Question(
              id: 'bad',
              type: QuestionType.trueFalse,
              text: 'Broken',
              options: const <OptionItem>[
                OptionItem(id: 'a', text: 'Only one'),
              ],
              correctOptionIds: <String>{'a'},
            ),
          ],
        ),
      );

      expect(
        issues.any(
          (QuizValidationIssue issue) =>
              issue.code == 'question.true_false.invalid_option_count',
        ),
        isTrue,
      );
    });
  });

  group('QuestionType.matching', () {
    final Question question = Question(
      id: 'q_match',
      type: QuestionType.matching,
      text: 'Match countries to capitals',
      options: const <OptionItem>[
        OptionItem(id: 'france', text: 'France'),
        OptionItem(id: 'japan', text: 'Japan'),
      ],
      matchTargets: const <OptionItem>[
        OptionItem(id: 'paris', text: 'Paris'),
        OptionItem(id: 'tokyo', text: 'Tokyo'),
      ],
      correctMatches: <String, String>{'france': 'paris', 'japan': 'tokyo'},
      points: 2,
    );

    test('evaluates exact matching answers', () {
      const QuizEvaluator evaluator = QuizEvaluator();
      final EvaluationResult result = evaluator.evaluate(
        quiz: Quiz(questions: <Question>[question]),
        answers: <UserAnswer>[
          UserAnswer(
            questionId: 'q_match',
            matchedOptionIds: <String, String>{
              'france': 'paris',
              'japan': 'tokyo',
            },
          ),
        ],
      );

      expect(result.correctCount, 1);
      expect(result.totalScore, 2);
    });

    test('supports partial credit for matching', () {
      const QuizEvaluator evaluator = QuizEvaluator();
      final EvaluationResult result = evaluator.evaluate(
        quiz: Quiz(questions: <Question>[question]),
        answers: <UserAnswer>[
          UserAnswer(
            questionId: 'q_match',
            matchedOptionIds: <String, String>{
              'france': 'paris',
              'japan': 'paris',
            },
          ),
        ],
        scoringMode: ScoringMode.partialCredit,
      );

      expect(result.totalScore, 1);
      expect(result.correctCount, 0);
    });

    test('parses matching markdown pairs', () {
      const String source = '''
# Geography

## q_match
Type: matching
Question: Match countries to capitals
- france: France => paris: Paris
- japan: Japan => tokyo: Tokyo
''';

      final Quiz quiz = const MarkdownQuizParser().parse(source);
      expect(quiz.questions.single.type, QuestionType.matching);
      expect(quiz.questions.single.correctMatches['france'], 'paris');
      expect(quiz.questions.single.matchTargets.length, 2);
    });
  });

  group('unknown question type', () {
    test('Question.fromJson throws on unknown type', () {
      expect(
        () => Question.fromJson(<String, dynamic>{
          'id': 'q1',
          'type': 'fill_blank',
          'text': '???',
          'options': <Map<String, String>>[
            <String, String>{'id': 'a', 'text': 'A'},
            <String, String>{'id': 'b', 'text': 'B'},
          ],
          'correct_option_ids': <String>['a'],
        }),
        throwsA(isA<QuizFormatException>()),
      );
    });

    test('tryParse returns null for unknown values', () {
      expect(QuestionType.tryParse('fill_blank'), isNull);
      expect(QuestionType.tryParse('true_false'), QuestionType.trueFalse);
      expect(QuestionType.tryParse('matching'), QuestionType.matching);
    });
  });
}

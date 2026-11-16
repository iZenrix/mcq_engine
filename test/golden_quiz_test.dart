import 'dart:io';

import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('golden fixtures', () {
    final String dataDir = [
      'example/data',
      '../example/data',
    ].firstWhere((String path) => Directory(path).existsSync());

    test('JSON and Markdown fixtures parse to equivalent quiz shapes', () {
      final String jsonSource = File(
        '$dataDir/basic_math.json',
      ).readAsStringSync();
      final String markdownSource = File(
        '$dataDir/basic_math.md',
      ).readAsStringSync();

      final Quiz jsonQuiz = const JsonQuizParser().parseString(jsonSource);
      final Quiz markdownQuiz = const MarkdownQuizParser().parse(
        markdownSource,
      );

      expect(jsonQuiz.title, markdownQuiz.title);
      expect(jsonQuiz.description, markdownQuiz.description);
      expect(jsonQuiz.passingPercentage, markdownQuiz.passingPercentage);
      expect(jsonQuiz.questions.length, markdownQuiz.questions.length);

      for (var i = 0; i < jsonQuiz.questions.length; i++) {
        final Question jsonQuestion = jsonQuiz.questions[i];
        final Question markdownQuestion = markdownQuiz.questions[i];

        expect(jsonQuestion.id, markdownQuestion.id);
        expect(jsonQuestion.type, markdownQuestion.type);
        expect(jsonQuestion.points, markdownQuestion.points);
        expect(jsonQuestion.options.length, markdownQuestion.options.length);
      }
    });

    test('JSON fixture evaluates known answers to a full pass', () {
      final String jsonSource = File(
        '$dataDir/basic_math.json',
      ).readAsStringSync();
      final Quiz quiz = const JsonQuizParser().parseString(jsonSource);

      final EvaluationResult result = const QuizEvaluator().evaluate(
        quiz: quiz,
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
          UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'b', 'c'}),
          UserAnswer(questionId: 'q3', selectedOptionIds: <String>{'t'}),
          UserAnswer(
            questionId: 'q4',
            matchedOptionIds: <String, String>{'add': 'four', 'mul': 'six'},
          ),
        ],
      );

      expect(result.totalQuestions, 4);
      expect(result.correctCount, 4);
      expect(result.percentage, 100);
      expect(result.passed, isTrue);
    });
  });
}

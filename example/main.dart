// ignore_for_file: avoid_print

import 'package:mcq_engine/mcq_engine.dart';

void main() {
  const JsonQuizParser parser = JsonQuizParser();
  final Quiz quiz = parser.parseString('''
  {
    "id": "quiz_math_basic",
    "title": "Basic Math Quiz",
    "questions": [
      {
        "id": "q1",
        "type": "single_choice",
        "text": "2 + 2 = ?",
        "options": [
          {"id": "a", "text": "3"},
          {"id": "b", "text": "4"}
        ],
        "correct_option_ids": ["b"]
      }
    ]
  }
  ''');

  const QuizEvaluator evaluator = QuizEvaluator();
  final EvaluationResult result = evaluator.evaluate(
    quiz: quiz,
    answers: <UserAnswer>[
      UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
    ],
  );

  print('Score: ${result.totalScore}/${result.maxScore}');
}

import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  test('json parse and evaluate works', () {
    const JsonQuizParser parser = JsonQuizParser();
    final Quiz quiz = parser.parseString('''
    {
      "title": "Quiz",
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

    expect(result.correctCount, 1);
    expect(result.percentage, 100);
  });
}

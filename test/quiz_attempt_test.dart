import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('QuizAttempt', () {
    test('supports json serialization', () {
      final QuizAttempt attempt = QuizAttempt(
        id: 'attempt_1',
        quizId: 'quiz_1',
        answers: <UserAnswer>[
          UserAnswer(
            questionId: 'q1',
            selectedOptionIds: <String>{'a'},
          ),
        ],
        startedAt: DateTime.parse('2026-03-30T10:00:00.000Z'),
      );

      final QuizAttempt restored = QuizAttempt.fromJson(attempt.toJson());
      expect(restored, attempt);
    });
  });

  group('QuizAttemptSummary', () {
    test('supports json serialization', () {
      final QuizAttemptSummary summary = QuizAttemptSummary(
        attemptId: 'attempt_1',
        quizId: 'quiz_1',
        totalQuestions: 10,
        answeredCount: 9,
        unansweredCount: 1,
        correctCount: 8,
        wrongCount: 1,
        totalScore: 8,
        maxScore: 10,
        submittedAt: DateTime.parse('2026-03-30T10:10:00.000Z'),
      );

      final QuizAttemptSummary restored =
          QuizAttemptSummary.fromJson(summary.toJson());
      expect(restored, summary);
    });
  });

  group('AttemptSerializer', () {
    test('builds summary from attempt and evaluation result', () {
      final QuizAttempt attempt = QuizAttempt(
        id: 'attempt_1',
        quizId: 'quiz_1',
        answers: <UserAnswer>[
          UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
        ],
        startedAt: DateTime.parse('2026-03-30T10:00:00.000Z'),
        submittedAt: DateTime.parse('2026-03-30T10:10:00.000Z'),
        status: QuizAttemptStatus.submitted,
      );

      final EvaluationResult result = EvaluationResult(
        questionResults: <QuestionResult>[
          QuestionResult(
            questionId: 'q1',
            isCorrect: true,
            isAnswered: true,
            selectedOptionIds: <String>{'b'},
            correctOptionIds: <String>{'b'},
            score: 1,
            maxScore: 1,
          ),
        ],
        totalQuestions: 1,
        answeredCount: 1,
        unansweredCount: 0,
        correctCount: 1,
        wrongCount: 0,
        totalScore: 1,
        maxScore: 1,
      );

      const AttemptSerializer serializer = AttemptSerializer();
      final QuizAttemptSummary summary = serializer.buildSummary(
        attempt: attempt,
        evaluationResult: result,
      );

      expect(summary.attemptId, 'attempt_1');
      expect(summary.quizId, 'quiz_1');
      expect(summary.correctCount, 1);
      expect(summary.percentage, 100);
    });
  });
}

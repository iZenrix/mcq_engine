import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('QuizAttemptSession', () {
    final Quiz quiz = Quiz(
      id: 'quiz_session',
      title: 'Session Quiz',
      passingPercentage: 50,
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
          points: 2,
        ),
        Question(
          id: 'q2',
          type: QuestionType.singleChoice,
          text: '3 + 1 = ?',
          options: <OptionItem>[
            const OptionItem(id: 'a', text: '3'),
            const OptionItem(id: 'b', text: '4'),
          ],
          correctOptionIds: <String>{'b'},
        ),
      ],
    );

    test('supports start answer finish workflow', () {
      final QuizAttemptSession session = QuizAttemptSession.start(
        quiz: quiz,
        attemptId: 'attempt_1',
        config: const QuizConfig(seed: 7),
      );

      session.answerQuestion('q1', <String>{'b'});
      session.answer(
        UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'b'}),
      );

      final EvaluationResult result = session.finish(
        submittedAt: DateTime.utc(2026, 11, 14),
      );

      expect(session.isFinished, isTrue);
      expect(session.attempt.status, QuizAttemptStatus.submitted);
      expect(result.totalScore, 3);
      expect(result.passed, isTrue);
      expect(session.summary, isNotNull);
      expect(session.summary!.correctCount, 2);
    });

    test('throws when answering after finish', () {
      final QuizAttemptSession session = QuizAttemptSession.start(
        quiz: quiz,
        attemptId: 'attempt_2',
      );

      session.answerQuestion('q1', <String>{'b'});
      session.finish();

      expect(
        () => session.answerQuestion('q2', <String>{'b'}),
        throwsStateError,
      );
    });
  });
}

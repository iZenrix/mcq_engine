import '../core/models/quiz_attempt.dart';
import '../core/models/quiz_attempt_summary.dart';
import '../evaluation/evaluation_result.dart';

/// Helper methods for converting attempt-related objects.
class AttemptSerializer {
  /// Creates a new [AttemptSerializer].
  const AttemptSerializer();

  /// Builds a lightweight summary from an attempt and an evaluation result.
  QuizAttemptSummary buildSummary({
    required QuizAttempt attempt,
    required EvaluationResult evaluationResult,
  }) {
    return QuizAttemptSummary(
      attemptId: attempt.id,
      quizId: attempt.quizId,
      totalQuestions: evaluationResult.totalQuestions,
      answeredCount: evaluationResult.answeredCount,
      unansweredCount: evaluationResult.unansweredCount,
      correctCount: evaluationResult.correctCount,
      wrongCount: evaluationResult.wrongCount,
      totalScore: evaluationResult.totalScore,
      maxScore: evaluationResult.maxScore,
      submittedAt: attempt.submittedAt ?? DateTime.now(),
    );
  }

  /// Serializes a list of answers into a questionId-keyed map.
  Map<String, List<String>> answersToMap(QuizAttempt attempt) {
    final Map<String, List<String>> result = <String, List<String>>{};

    for (final answer in attempt.answers) {
      if (answer.selectedOptionIds.isNotEmpty) {
        result[answer.questionId] = answer.selectedOptionIds.toList();
      } else {
        result[answer.questionId] = answer.matchedOptionIds.entries
            .map((MapEntry<String, String> e) => '${e.key}=>${e.value}')
            .toList();
      }
    }

    return result;
  }
}

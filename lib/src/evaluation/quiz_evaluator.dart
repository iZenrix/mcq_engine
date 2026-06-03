import '../core/enums/scoring_mode.dart';
import '../core/models/question.dart';
import '../core/models/quiz.dart';
import '../core/models/user_answer.dart';
import '../core/validators/quiz_validator.dart';
import 'evaluation_result.dart';
import 'question_result.dart';

/// Evaluates user answers against a quiz.
class QuizEvaluator {
  /// Creates a new [QuizEvaluator].
  const QuizEvaluator({
    this.validator = const QuizValidator(),
    this.validateQuizBeforeEvaluation = true,
  });

  /// Validator used before evaluation.
  final QuizValidator validator;

  /// Whether to validate the quiz before evaluating answers.
  final bool validateQuizBeforeEvaluation;

  /// Evaluates [answers] against the given [quiz].
  EvaluationResult evaluate({
    required Quiz quiz,
    required List<UserAnswer> answers,
    ScoringMode scoringMode = ScoringMode.exactMatch,
  }) {
    if (validateQuizBeforeEvaluation) {
      validator.validateOrThrow(quiz);
    }

    final Map<String, UserAnswer> answerMap = <String, UserAnswer>{};
    for (final UserAnswer answer in answers) {
      answerMap[answer.questionId] = answer;
    }

    final List<QuestionResult> results = <QuestionResult>[];

    for (final Question question in quiz.questions) {
      final UserAnswer? userAnswer = answerMap[question.id];
      results.add(
        _evaluateQuestion(
          question: question,
          userAnswer: userAnswer,
          scoringMode: scoringMode,
        ),
      );
    }

    final int totalQuestions = results.length;
    final int answeredCount =
        results.where((QuestionResult result) => result.isAnswered).length;
    final int unansweredCount =
        results.where((QuestionResult result) => result.isUnanswered).length;
    final int correctCount =
        results.where((QuestionResult result) => result.isCorrect).length;
    final int wrongCount = answeredCount - correctCount;
    final double totalScore = results.fold<double>(
      0,
      (double sum, QuestionResult result) => sum + result.score,
    );
    final double maxScore = results.fold<double>(
      0,
      (double sum, QuestionResult result) => sum + result.maxScore,
    );

    return EvaluationResult(
      questionResults: results,
      totalQuestions: totalQuestions,
      answeredCount: answeredCount,
      unansweredCount: unansweredCount,
      correctCount: correctCount,
      wrongCount: wrongCount,
      totalScore: totalScore,
      maxScore: maxScore,
    );
  }

  QuestionResult _evaluateQuestion({
    required Question question,
    required UserAnswer? userAnswer,
    required ScoringMode scoringMode,
  }) {
    final Set<String> selected =
        userAnswer?.selectedOptionIds ?? const <String>{};
    final bool isAnswered = selected.isNotEmpty;

    switch (scoringMode) {
      case ScoringMode.exactMatch:
        final bool isCorrect = _setEquals(selected, question.correctOptionIds);

        return QuestionResult(
          questionId: question.id,
          isCorrect: isCorrect,
          isAnswered: isAnswered,
          selectedOptionIds: selected,
          correctOptionIds: question.correctOptionIds,
          score: isCorrect ? 1 : 0,
          maxScore: 1,
        );

      case ScoringMode.partialCredit:
        return _evaluateWithPartialCredit(
          question: question,
          selected: selected,
          isAnswered: isAnswered,
        );
    }
  }

  QuestionResult _evaluateWithPartialCredit({
    required Question question,
    required Set<String> selected,
    required bool isAnswered,
  }) {
    if (!isAnswered) {
      return QuestionResult(
        questionId: question.id,
        isCorrect: false,
        isAnswered: false,
        selectedOptionIds: selected,
        correctOptionIds: question.correctOptionIds,
        score: 0,
        maxScore: 1,
      );
    }

    final Set<String> correct = question.correctOptionIds;
    final int matchedCorrect = selected.where(correct.contains).length;
    final int incorrectSelected =
        selected.where((String id) => !correct.contains(id)).length;

    double rawScore = 0;
    if (correct.isNotEmpty) {
      rawScore = matchedCorrect / correct.length;
    }

    if (incorrectSelected > 0 && question.options.isNotEmpty) {
      rawScore -= incorrectSelected / question.options.length;
    }

    if (rawScore < 0) {
      rawScore = 0;
    }
    if (rawScore > 1) {
      rawScore = 1;
    }

    final bool isCorrect = _setEquals(selected, correct);

    return QuestionResult(
      questionId: question.id,
      isCorrect: isCorrect,
      isAnswered: isAnswered,
      selectedOptionIds: selected,
      correctOptionIds: correct,
      score: rawScore,
      maxScore: 1,
    );
  }
}

bool _setEquals<T>(Set<T> a, Set<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (final T item in a) {
    if (!b.contains(item)) {
      return false;
    }
  }
  return true;
}

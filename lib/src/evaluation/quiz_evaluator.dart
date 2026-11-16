import '../core/enums/question_type.dart';
import '../core/enums/scoring_mode.dart';
import '../core/enums/validation_mode.dart';
import '../core/models/question.dart';
import '../core/models/quiz.dart';
import '../core/models/user_answer.dart';
import '../core/validators/quiz_validation_issue.dart';
import '../core/validators/quiz_validator.dart';
import '../utils/collection_utils.dart';
import 'evaluation_result.dart';
import 'question_result.dart';

/// Evaluates user answers against a quiz.
class QuizEvaluator {
  /// Creates a new [QuizEvaluator].
  ///
  /// Prefer [validationMode]. Set [validateQuizBeforeEvaluation] to `false` to
  /// skip validation entirely (equivalent to [ValidationMode.none]).
  const QuizEvaluator({
    this.validator = const QuizValidator(),
    this.validationMode = ValidationMode.strict,
    this.validateQuizBeforeEvaluation = true,
  });

  /// Validator used before evaluation.
  final QuizValidator validator;

  /// How quiz validation should be applied before scoring.
  final ValidationMode validationMode;

  /// Whether validation runs before scoring.
  ///
  /// When `false`, [validationMode] is ignored and validation is skipped.
  final bool validateQuizBeforeEvaluation;

  /// Evaluates [answers] against the given [quiz].
  ///
  /// [passingPercentage] overrides [Quiz.passingPercentage] when provided.
  EvaluationResult evaluate({
    required Quiz quiz,
    required List<UserAnswer> answers,
    ScoringMode scoringMode = ScoringMode.exactMatch,
    double? passingPercentage,
  }) {
    final List<QuizValidationIssue> validationIssues = <QuizValidationIssue>[];
    final ValidationMode effectiveMode = validateQuizBeforeEvaluation
        ? validationMode
        : ValidationMode.none;

    switch (effectiveMode) {
      case ValidationMode.strict:
        validator.validateOrThrow(quiz);
      case ValidationMode.soft:
        validationIssues.addAll(validator.validate(quiz));
      case ValidationMode.none:
        break;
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
    final int answeredCount = results
        .where((QuestionResult result) => result.isAnswered)
        .length;
    final int unansweredCount = results
        .where((QuestionResult result) => result.isUnanswered)
        .length;
    final int correctCount = results
        .where((QuestionResult result) => result.isCorrect)
        .length;
    final int wrongCount = answeredCount - correctCount;
    final double totalScore = results.fold<double>(
      0,
      (double sum, QuestionResult result) => sum + result.score,
    );
    final double maxScore = results.fold<double>(
      0,
      (double sum, QuestionResult result) => sum + result.maxScore,
    );

    final double? threshold = passingPercentage ?? quiz.passingPercentage;
    final bool? passed = threshold == null
        ? null
        : _percentage(totalScore, maxScore) >= threshold;

    return EvaluationResult(
      questionResults: results,
      totalQuestions: totalQuestions,
      answeredCount: answeredCount,
      unansweredCount: unansweredCount,
      correctCount: correctCount,
      wrongCount: wrongCount,
      totalScore: totalScore,
      maxScore: maxScore,
      passingPercentage: threshold,
      passed: passed,
      validationIssues: validationIssues,
    );
  }

  QuestionResult _evaluateQuestion({
    required Question question,
    required UserAnswer? userAnswer,
    required ScoringMode scoringMode,
  }) {
    if (question.type == QuestionType.matching) {
      return _evaluateMatching(
        question: question,
        userAnswer: userAnswer,
        scoringMode: scoringMode,
      );
    }

    final Set<String> selected =
        userAnswer?.selectedOptionIds ?? const <String>{};
    final bool isAnswered = selected.isNotEmpty;
    final double points = question.points;

    switch (scoringMode) {
      case ScoringMode.exactMatch:
        final bool isCorrect = setEqualsByValue(
          selected,
          question.correctOptionIds,
        );

        return QuestionResult(
          questionId: question.id,
          isCorrect: isCorrect,
          isAnswered: isAnswered,
          selectedOptionIds: selected,
          correctOptionIds: question.correctOptionIds,
          score: isCorrect ? points : 0,
          maxScore: points,
        );

      case ScoringMode.partialCredit:
        return _evaluateWithPartialCredit(
          question: question,
          selected: selected,
          isAnswered: isAnswered,
        );

      case ScoringMode.negativeMarking:
        final bool isCorrect = setEqualsByValue(
          selected,
          question.correctOptionIds,
        );

        double score = 0;
        if (isAnswered) {
          score = isCorrect ? points : -points;
        }

        return QuestionResult(
          questionId: question.id,
          isCorrect: isCorrect,
          isAnswered: isAnswered,
          selectedOptionIds: selected,
          correctOptionIds: question.correctOptionIds,
          score: score,
          maxScore: points,
        );
    }
  }

  QuestionResult _evaluateMatching({
    required Question question,
    required UserAnswer? userAnswer,
    required ScoringMode scoringMode,
  }) {
    final Map<String, String> selected =
        userAnswer?.matchedOptionIds ?? const <String, String>{};
    final Map<String, String> correct = question.correctMatches;
    final bool isAnswered = selected.isNotEmpty;
    final double points = question.points;
    final Set<String> selectedEncoded = _encodeMatches(selected);
    final Set<String> correctEncoded = _encodeMatches(correct);

    final int pairCount = correct.isEmpty ? 0 : correct.length;
    int matchedPairs = 0;
    for (final MapEntry<String, String> entry in correct.entries) {
      if (selected[entry.key] == entry.value) {
        matchedPairs++;
      }
    }

    final bool isCorrect =
        isAnswered && setEqualsByValue(selectedEncoded, correctEncoded);

    switch (scoringMode) {
      case ScoringMode.exactMatch:
        return QuestionResult(
          questionId: question.id,
          isCorrect: isCorrect,
          isAnswered: isAnswered,
          selectedOptionIds: selectedEncoded,
          correctOptionIds: correctEncoded,
          score: isCorrect ? points : 0,
          maxScore: points,
        );

      case ScoringMode.partialCredit:
        final double ratio = !isAnswered || pairCount == 0
            ? 0
            : matchedPairs / pairCount;
        return QuestionResult(
          questionId: question.id,
          isCorrect: isCorrect,
          isAnswered: isAnswered,
          selectedOptionIds: selectedEncoded,
          correctOptionIds: correctEncoded,
          score: ratio * points,
          maxScore: points,
        );

      case ScoringMode.negativeMarking:
        double score = 0;
        if (isAnswered) {
          score = isCorrect ? points : -points;
        }
        return QuestionResult(
          questionId: question.id,
          isCorrect: isCorrect,
          isAnswered: isAnswered,
          selectedOptionIds: selectedEncoded,
          correctOptionIds: correctEncoded,
          score: score,
          maxScore: points,
        );
    }
  }

  QuestionResult _evaluateWithPartialCredit({
    required Question question,
    required Set<String> selected,
    required bool isAnswered,
  }) {
    final double points = question.points;

    if (!isAnswered) {
      return QuestionResult(
        questionId: question.id,
        isCorrect: false,
        isAnswered: false,
        selectedOptionIds: selected,
        correctOptionIds: question.correctOptionIds,
        score: 0,
        maxScore: points,
      );
    }

    final Set<String> correct = question.correctOptionIds;
    final int matchedCorrect = selected.where(correct.contains).length;
    final int incorrectSelected = selected
        .where((String id) => !correct.contains(id))
        .length;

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

    final bool isCorrect = setEqualsByValue(selected, correct);

    return QuestionResult(
      questionId: question.id,
      isCorrect: isCorrect,
      isAnswered: isAnswered,
      selectedOptionIds: selected,
      correctOptionIds: correct,
      score: rawScore * points,
      maxScore: points,
    );
  }

  Set<String> _encodeMatches(Map<String, String> matches) {
    return matches.entries
        .map((MapEntry<String, String> e) => '${e.key}=>${e.value}')
        .toSet();
  }

  double _percentage(double totalScore, double maxScore) {
    if (maxScore == 0) {
      return 0;
    }
    return (totalScore / maxScore) * 100;
  }
}

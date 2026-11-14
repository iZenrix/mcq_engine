import 'package:meta/meta.dart';

import '../core/validators/quiz_validation_issue.dart';
import '../utils/collection_utils.dart';
import 'question_result.dart';

/// Represents the full evaluation result for a quiz attempt.
@immutable
class EvaluationResult {
  /// Creates a new [EvaluationResult].
  EvaluationResult({
    required List<QuestionResult> questionResults,
    required this.totalQuestions,
    required this.answeredCount,
    required this.unansweredCount,
    required this.correctCount,
    required this.wrongCount,
    required this.totalScore,
    required this.maxScore,
    this.passingPercentage,
    this.passed,
    List<QuizValidationIssue> validationIssues = const <QuizValidationIssue>[],
  }) : questionResults = List<QuestionResult>.unmodifiable(questionResults),
       validationIssues = List<QuizValidationIssue>.unmodifiable(
         validationIssues,
       );

  /// Creates an [EvaluationResult] from JSON.
  factory EvaluationResult.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawResults =
        (json['question_results'] as List<dynamic>? ?? <dynamic>[]);
    final List<dynamic> rawIssues =
        (json['validation_issues'] as List<dynamic>? ?? <dynamic>[]);

    return EvaluationResult(
      questionResults: rawResults
          .map(
            (dynamic item) => QuestionResult.fromJson(
              (item as Map<Object?, Object?>).cast<String, dynamic>(),
            ),
          )
          .toList(),
      totalQuestions: (json['total_questions'] as num?)?.toInt() ?? 0,
      answeredCount: (json['answered_count'] as num?)?.toInt() ?? 0,
      unansweredCount: (json['unanswered_count'] as num?)?.toInt() ?? 0,
      correctCount: (json['correct_count'] as num?)?.toInt() ?? 0,
      wrongCount: (json['wrong_count'] as num?)?.toInt() ?? 0,
      totalScore: (json['total_score'] as num?)?.toDouble() ?? 0,
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 0,
      passingPercentage: (json['passing_percentage'] as num?)?.toDouble(),
      passed: json['passed'] as bool?,
      validationIssues: rawIssues
          .map(
            (dynamic item) => QuizValidationIssue.fromJson(
              (item as Map<Object?, Object?>).cast<String, dynamic>(),
            ),
          )
          .toList(),
    );
  }

  /// Per-question evaluation results.
  final List<QuestionResult> questionResults;

  /// Total number of questions in the quiz.
  final int totalQuestions;

  /// Number of answered questions.
  final int answeredCount;

  /// Number of unanswered questions.
  final int unansweredCount;

  /// Number of correctly answered questions.
  final int correctCount;

  /// Number of incorrectly answered questions.
  final int wrongCount;

  /// Total awarded score.
  final double totalScore;

  /// Maximum possible score.
  final double maxScore;

  /// Passing threshold percentage used for this evaluation, if any.
  final double? passingPercentage;

  /// Whether the attempt passed the threshold.
  ///
  /// `null` when no passing threshold was configured.
  final bool? passed;

  /// Validation issues collected when using [ValidationMode.soft].
  final List<QuizValidationIssue> validationIssues;

  /// Score ratio in the range of awarded score over max score.
  double get scoreRatio {
    if (maxScore == 0) {
      return 0;
    }
    return totalScore / maxScore;
  }

  /// Score percentage (`scoreRatio * 100`).
  double get percentage => scoreRatio * 100;

  /// Creates a new [EvaluationResult] with updated values.
  EvaluationResult copyWith({
    List<QuestionResult>? questionResults,
    int? totalQuestions,
    int? answeredCount,
    int? unansweredCount,
    int? correctCount,
    int? wrongCount,
    double? totalScore,
    double? maxScore,
    Object? passingPercentage = _sentinel,
    Object? passed = _sentinel,
    List<QuizValidationIssue>? validationIssues,
  }) {
    return EvaluationResult(
      questionResults: questionResults ?? this.questionResults,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      answeredCount: answeredCount ?? this.answeredCount,
      unansweredCount: unansweredCount ?? this.unansweredCount,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      totalScore: totalScore ?? this.totalScore,
      maxScore: maxScore ?? this.maxScore,
      passingPercentage: identical(passingPercentage, _sentinel)
          ? this.passingPercentage
          : passingPercentage as double?,
      passed: identical(passed, _sentinel) ? this.passed : passed as bool?,
      validationIssues: validationIssues ?? this.validationIssues,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'question_results': questionResults
          .map((QuestionResult item) => item.toJson())
          .toList(),
      'total_questions': totalQuestions,
      'answered_count': answeredCount,
      'unanswered_count': unansweredCount,
      'correct_count': correctCount,
      'wrong_count': wrongCount,
      'total_score': totalScore,
      'max_score': maxScore,
      'score_ratio': scoreRatio,
      'percentage': percentage,
      'passing_percentage': passingPercentage,
      'passed': passed,
      'validation_issues': validationIssues
          .map((QuizValidationIssue item) => item.toJson())
          .toList(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is EvaluationResult &&
        listEqualsByValue(other.questionResults, questionResults) &&
        other.totalQuestions == totalQuestions &&
        other.answeredCount == answeredCount &&
        other.unansweredCount == unansweredCount &&
        other.correctCount == correctCount &&
        other.wrongCount == wrongCount &&
        other.totalScore == totalScore &&
        other.maxScore == maxScore &&
        other.passingPercentage == passingPercentage &&
        other.passed == passed &&
        listEqualsByValue(other.validationIssues, validationIssues);
  }

  @override
  int get hashCode {
    return Object.hash(
      Object.hashAll(questionResults),
      totalQuestions,
      answeredCount,
      unansweredCount,
      correctCount,
      wrongCount,
      totalScore,
      maxScore,
      passingPercentage,
      passed,
      Object.hashAll(validationIssues),
    );
  }

  @override
  String toString() {
    return 'EvaluationResult('
        'questionResults: $questionResults, '
        'totalQuestions: $totalQuestions, '
        'answeredCount: $answeredCount, '
        'unansweredCount: $unansweredCount, '
        'correctCount: $correctCount, '
        'wrongCount: $wrongCount, '
        'totalScore: $totalScore, '
        'maxScore: $maxScore, '
        'passingPercentage: $passingPercentage, '
        'passed: $passed, '
        'validationIssues: $validationIssues'
        ')';
  }
}

const Object _sentinel = Object();

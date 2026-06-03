import 'package:meta/meta.dart';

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
  }) : questionResults = List<QuestionResult>.unmodifiable(questionResults);

  /// Creates an [EvaluationResult] from JSON.
  factory EvaluationResult.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawResults =
        (json['question_results'] as List<dynamic>? ?? <dynamic>[]);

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

  /// Score ratio in the range 0.0 to 1.0.
  double get scoreRatio {
    if (maxScore == 0) {
      return 0;
    }
    return totalScore / maxScore;
  }

  /// Score percentage in the range 0.0 to 100.0.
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
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'question_results':
          questionResults.map((QuestionResult item) => item.toJson()).toList(),
      'total_questions': totalQuestions,
      'answered_count': answeredCount,
      'unanswered_count': unansweredCount,
      'correct_count': correctCount,
      'wrong_count': wrongCount,
      'total_score': totalScore,
      'max_score': maxScore,
      'score_ratio': scoreRatio,
      'percentage': percentage,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is EvaluationResult &&
        _listEquals(other.questionResults, questionResults) &&
        other.totalQuestions == totalQuestions &&
        other.answeredCount == answeredCount &&
        other.unansweredCount == unansweredCount &&
        other.correctCount == correctCount &&
        other.wrongCount == wrongCount &&
        other.totalScore == totalScore &&
        other.maxScore == maxScore;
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
        'maxScore: $maxScore'
        ')';
  }
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
      return false;
    }
  }
  return true;
}

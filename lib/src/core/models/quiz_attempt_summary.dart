import 'package:meta/meta.dart';

/// Represents a lightweight persisted summary of a completed attempt.
@immutable
class QuizAttemptSummary {
  /// Creates a new [QuizAttemptSummary].
  const QuizAttemptSummary({
    required this.attemptId,
    required this.quizId,
    required this.totalQuestions,
    required this.answeredCount,
    required this.unansweredCount,
    required this.correctCount,
    required this.wrongCount,
    required this.totalScore,
    required this.maxScore,
    required this.submittedAt,
  });

  /// Creates a [QuizAttemptSummary] from JSON.
  factory QuizAttemptSummary.fromJson(Map<String, dynamic> json) {
    return QuizAttemptSummary(
      attemptId: (json['attempt_id'] ?? '').toString(),
      quizId: (json['quiz_id'] ?? '').toString(),
      totalQuestions: (json['total_questions'] as num?)?.toInt() ?? 0,
      answeredCount: (json['answered_count'] as num?)?.toInt() ?? 0,
      unansweredCount: (json['unanswered_count'] as num?)?.toInt() ?? 0,
      correctCount: (json['correct_count'] as num?)?.toInt() ?? 0,
      wrongCount: (json['wrong_count'] as num?)?.toInt() ?? 0,
      totalScore: (json['total_score'] as num?)?.toDouble() ?? 0,
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 0,
      submittedAt: DateTime.parse(
        (json['submitted_at'] ?? DateTime.now().toIso8601String()).toString(),
      ),
    );
  }

  /// Attempt identifier.
  final String attemptId;

  /// Quiz identifier.
  final String quizId;

  /// Total number of questions.
  final int totalQuestions;

  /// Number of answered questions.
  final int answeredCount;

  /// Number of unanswered questions.
  final int unansweredCount;

  /// Number of correct answers.
  final int correctCount;

  /// Number of wrong answers.
  final int wrongCount;

  /// Awarded score.
  final double totalScore;

  /// Maximum possible score.
  final double maxScore;

  /// Submission time.
  final DateTime submittedAt;

  /// Percentage score in the range 0..100.
  double get percentage {
    if (maxScore == 0) {
      return 0;
    }
    return (totalScore / maxScore) * 100;
  }

  /// Creates a new [QuizAttemptSummary] with updated values.
  QuizAttemptSummary copyWith({
    String? attemptId,
    String? quizId,
    int? totalQuestions,
    int? answeredCount,
    int? unansweredCount,
    int? correctCount,
    int? wrongCount,
    double? totalScore,
    double? maxScore,
    DateTime? submittedAt,
  }) {
    return QuizAttemptSummary(
      attemptId: attemptId ?? this.attemptId,
      quizId: quizId ?? this.quizId,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      answeredCount: answeredCount ?? this.answeredCount,
      unansweredCount: unansweredCount ?? this.unansweredCount,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      totalScore: totalScore ?? this.totalScore,
      maxScore: maxScore ?? this.maxScore,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'attempt_id': attemptId,
      'quiz_id': quizId,
      'total_questions': totalQuestions,
      'answered_count': answeredCount,
      'unanswered_count': unansweredCount,
      'correct_count': correctCount,
      'wrong_count': wrongCount,
      'total_score': totalScore,
      'max_score': maxScore,
      'submitted_at': submittedAt.toIso8601String(),
      'percentage': percentage,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is QuizAttemptSummary &&
        other.attemptId == attemptId &&
        other.quizId == quizId &&
        other.totalQuestions == totalQuestions &&
        other.answeredCount == answeredCount &&
        other.unansweredCount == unansweredCount &&
        other.correctCount == correctCount &&
        other.wrongCount == wrongCount &&
        other.totalScore == totalScore &&
        other.maxScore == maxScore &&
        other.submittedAt == submittedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      attemptId,
      quizId,
      totalQuestions,
      answeredCount,
      unansweredCount,
      correctCount,
      wrongCount,
      totalScore,
      maxScore,
      submittedAt,
    );
  }

  @override
  String toString() {
    return 'QuizAttemptSummary('
        'attemptId: $attemptId, '
        'quizId: $quizId, '
        'totalQuestions: $totalQuestions, '
        'answeredCount: $answeredCount, '
        'unansweredCount: $unansweredCount, '
        'correctCount: $correctCount, '
        'wrongCount: $wrongCount, '
        'totalScore: $totalScore, '
        'maxScore: $maxScore, '
        'submittedAt: $submittedAt'
        ')';
  }
}

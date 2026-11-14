import 'package:meta/meta.dart';

/// Represents a single validation problem found in quiz data.
@immutable
class QuizValidationIssue {
  /// Creates a new [QuizValidationIssue].
  const QuizValidationIssue({
    required this.code,
    required this.message,
    this.questionId,
    this.optionId,
  });

  /// Creates a [QuizValidationIssue] from JSON.
  factory QuizValidationIssue.fromJson(Map<String, dynamic> json) {
    return QuizValidationIssue(
      code: (json['code'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      questionId: json['question_id']?.toString(),
      optionId: json['option_id']?.toString(),
    );
  }

  /// Machine-friendly error code.
  final String code;

  /// Human-readable explanation.
  final String message;

  /// Related question ID, if any.
  final String? questionId;

  /// Related option ID, if any.
  final String? optionId;

  /// Creates a new [QuizValidationIssue] with updated values.
  QuizValidationIssue copyWith({
    String? code,
    String? message,
    Object? questionId = _sentinel,
    Object? optionId = _sentinel,
  }) {
    return QuizValidationIssue(
      code: code ?? this.code,
      message: message ?? this.message,
      questionId: identical(questionId, _sentinel)
          ? this.questionId
          : questionId as String?,
      optionId: identical(optionId, _sentinel)
          ? this.optionId
          : optionId as String?,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'code': code,
      'message': message,
      'question_id': questionId,
      'option_id': optionId,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is QuizValidationIssue &&
        other.code == code &&
        other.message == message &&
        other.questionId == questionId &&
        other.optionId == optionId;
  }

  @override
  int get hashCode => Object.hash(code, message, questionId, optionId);

  @override
  String toString() {
    return 'QuizValidationIssue('
        'code: $code, '
        'message: $message, '
        'questionId: $questionId, '
        'optionId: $optionId'
        ')';
  }
}

const Object _sentinel = Object();

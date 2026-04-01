
import '../validators/quiz_validation_issue.dart';

/// Thrown when quiz data is structurally invalid.
class QuizFormatException implements Exception {
  /// Creates a new [QuizFormatException].
  QuizFormatException({
    required this.message,
    this.issues = const <QuizValidationIssue>[],
    this.questionId,
  });

  /// Human-readable error message.
  final String message;

  /// Detailed validation issues.
  final List<QuizValidationIssue> issues;

  /// Optional related question ID.
  final String? questionId;

  @override
  String toString() {
    final StringBuffer buffer = StringBuffer(
      'QuizFormatException: $message',
    );

    if (questionId != null) {
      buffer.write(' (questionId: $questionId)');
    }

    if (issues.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('Issues:');
      for (final QuizValidationIssue issue in issues) {
        buffer.writeln('- $issue');
      }
    }

    return buffer.toString().trimRight();
  }
}

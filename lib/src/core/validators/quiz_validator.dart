import '../enums/question_type.dart';
import '../errors/quiz_format_exception.dart';
import '../models/option_item.dart';
import '../models/question.dart';
import '../models/quiz.dart';
import 'quiz_validation_issue.dart';

/// Validates quiz structure before evaluation or runtime usage.
class QuizValidator {
  /// Creates a new [QuizValidator].
  const QuizValidator();

  /// Returns a list of issues found in the [quiz].
  List<QuizValidationIssue> validate(Quiz quiz) {
    final List<QuizValidationIssue> issues = <QuizValidationIssue>[];

    if (quiz.questions.isEmpty) {
      issues.add(
        const QuizValidationIssue(
          code: 'quiz.questions.empty',
          message: 'Quiz must contain at least one question.',
        ),
      );
      return issues;
    }

    final double? passingPercentage = quiz.passingPercentage;
    if (passingPercentage != null &&
        (passingPercentage < 0 || passingPercentage > 100)) {
      issues.add(
        QuizValidationIssue(
          code: 'quiz.passing_percentage.out_of_range',
          message:
              'Passing percentage must be between 0 and 100 inclusive. '
              'Got: $passingPercentage.',
        ),
      );
    }

    final Set<String> seenQuestionIds = <String>{};

    for (final Question question in quiz.questions) {
      _validateQuestion(question, issues, seenQuestionIds);
    }

    return issues;
  }

  /// Throws [QuizFormatException] if the [quiz] is invalid.
  void validateOrThrow(Quiz quiz) {
    final List<QuizValidationIssue> issues = validate(quiz);

    if (issues.isEmpty) {
      return;
    }

    throw QuizFormatException(
      message: 'Quiz validation failed.',
      issues: issues,
      questionId: issues.first.questionId,
    );
  }

  void _validateQuestion(
    Question question,
    List<QuizValidationIssue> issues,
    Set<String> seenQuestionIds,
  ) {
    final String questionId = question.id.trim();

    if (questionId.isEmpty) {
      issues.add(
        const QuizValidationIssue(
          code: 'question.id.empty',
          message: 'Question ID must not be empty.',
        ),
      );
    } else if (!seenQuestionIds.add(questionId)) {
      issues.add(
        QuizValidationIssue(
          code: 'question.id.duplicate',
          message: 'Duplicate question ID found: $questionId.',
          questionId: questionId,
        ),
      );
    }

    if (question.text.trim().isEmpty) {
      issues.add(
        QuizValidationIssue(
          code: 'question.text.empty',
          message: 'Question text must not be empty.',
          questionId: question.id,
        ),
      );
    }

    if (question.points <= 0) {
      issues.add(
        QuizValidationIssue(
          code: 'question.points.invalid',
          message: 'Question points must be greater than zero.',
          questionId: question.id,
        ),
      );
    }

    if (question.options.length < 2) {
      issues.add(
        QuizValidationIssue(
          code: 'question.options.too_few',
          message: 'Question must contain at least two options.',
          questionId: question.id,
        ),
      );
    }

    if (question.correctOptionIds.isEmpty) {
      issues.add(
        QuizValidationIssue(
          code: 'question.correct_options.empty',
          message: 'Question must define at least one correct option.',
          questionId: question.id,
        ),
      );
    }

    final Set<String> seenOptionIds = <String>{};
    final Set<String> availableOptionIds = <String>{};

    for (final OptionItem option in question.options) {
      final String optionId = option.id.trim();

      if (optionId.isEmpty) {
        issues.add(
          QuizValidationIssue(
            code: 'option.id.empty',
            message: 'Option ID must not be empty.',
            questionId: question.id,
          ),
        );
      } else {
        availableOptionIds.add(optionId);
      }

      if (option.text.trim().isEmpty) {
        issues.add(
          QuizValidationIssue(
            code: 'option.text.empty',
            message: 'Option text must not be empty.',
            questionId: question.id,
            optionId: option.id,
          ),
        );
      }

      if (optionId.isNotEmpty && !seenOptionIds.add(optionId)) {
        issues.add(
          QuizValidationIssue(
            code: 'option.id.duplicate',
            message: 'Duplicate option ID found: $optionId.',
            questionId: question.id,
            optionId: optionId,
          ),
        );
      }
    }

    for (final String correctId in question.correctOptionIds) {
      if (!availableOptionIds.contains(correctId)) {
        issues.add(
          QuizValidationIssue(
            code: 'question.correct_options.invalid_reference',
            message:
                'Correct option ID "$correctId" does not exist in options.',
            questionId: question.id,
            optionId: correctId,
          ),
        );
      }
    }

    if (question.type == QuestionType.singleChoice &&
        question.correctOptionIds.length != 1) {
      issues.add(
        QuizValidationIssue(
          code: 'question.single_choice.invalid_correct_count',
          message:
              'Single choice question must have exactly one correct option.',
          questionId: question.id,
        ),
      );
    }
  }
}

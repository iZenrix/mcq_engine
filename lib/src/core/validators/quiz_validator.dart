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

    final Set<String> availableOptionIds = _validateOptionList(
      question: question,
      options: question.options,
      issues: issues,
      minCount: question.type == QuestionType.trueFalse ? 2 : 2,
      idCodePrefix: 'option',
    );

    switch (question.type) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
        _validateChoiceAnswers(
          question: question,
          issues: issues,
          availableOptionIds: availableOptionIds,
          exactCorrectCount: 1,
        );
        if (question.type == QuestionType.trueFalse &&
            question.options.length != 2) {
          issues.add(
            QuizValidationIssue(
              code: 'question.true_false.invalid_option_count',
              message: 'True/false questions must have exactly two options.',
              questionId: question.id,
            ),
          );
        }
      case QuestionType.multipleChoice:
        _validateChoiceAnswers(
          question: question,
          issues: issues,
          availableOptionIds: availableOptionIds,
          exactCorrectCount: null,
        );
      case QuestionType.matching:
        _validateMatchingQuestion(
          question: question,
          issues: issues,
          promptIds: availableOptionIds,
        );
    }
  }

  Set<String> _validateOptionList({
    required Question question,
    required List<OptionItem> options,
    required List<QuizValidationIssue> issues,
    required int minCount,
    required String idCodePrefix,
  }) {
    if (options.length < minCount) {
      issues.add(
        QuizValidationIssue(
          code: 'question.$idCodePrefix.too_few',
          message:
              'Question must contain at least $minCount '
              '${idCodePrefix == 'option' ? 'options' : 'match targets'}.',
          questionId: question.id,
        ),
      );
    }

    final Set<String> seenOptionIds = <String>{};
    final Set<String> availableOptionIds = <String>{};

    for (final OptionItem option in options) {
      final String optionId = option.id.trim();

      if (optionId.isEmpty) {
        issues.add(
          QuizValidationIssue(
            code: '$idCodePrefix.id.empty',
            message: '${_label(idCodePrefix)} ID must not be empty.',
            questionId: question.id,
          ),
        );
      } else {
        availableOptionIds.add(optionId);
      }

      if (option.text.trim().isEmpty) {
        issues.add(
          QuizValidationIssue(
            code: '$idCodePrefix.text.empty',
            message: '${_label(idCodePrefix)} text must not be empty.',
            questionId: question.id,
            optionId: option.id,
          ),
        );
      }

      if (optionId.isNotEmpty && !seenOptionIds.add(optionId)) {
        issues.add(
          QuizValidationIssue(
            code: '$idCodePrefix.id.duplicate',
            message:
                'Duplicate ${_label(idCodePrefix).toLowerCase()} ID '
                'found: $optionId.',
            questionId: question.id,
            optionId: optionId,
          ),
        );
      }
    }

    return availableOptionIds;
  }

  void _validateChoiceAnswers({
    required Question question,
    required List<QuizValidationIssue> issues,
    required Set<String> availableOptionIds,
    required int? exactCorrectCount,
  }) {
    if (question.correctOptionIds.isEmpty) {
      issues.add(
        QuizValidationIssue(
          code: 'question.correct_options.empty',
          message: 'Question must define at least one correct option.',
          questionId: question.id,
        ),
      );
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

    if (exactCorrectCount != null &&
        question.correctOptionIds.length != exactCorrectCount) {
      issues.add(
        QuizValidationIssue(
          code: question.type == QuestionType.trueFalse
              ? 'question.true_false.invalid_correct_count'
              : 'question.single_choice.invalid_correct_count',
          message:
              '${question.type == QuestionType.trueFalse ? 'True/false' : 'Single choice'} '
              'question must have exactly one correct option.',
          questionId: question.id,
        ),
      );
    }
  }

  void _validateMatchingQuestion({
    required Question question,
    required List<QuizValidationIssue> issues,
    required Set<String> promptIds,
  }) {
    final Set<String> targetIds = _validateOptionList(
      question: question,
      options: question.matchTargets,
      issues: issues,
      minCount: 2,
      idCodePrefix: 'match_target',
    );

    if (question.correctMatches.isEmpty) {
      issues.add(
        QuizValidationIssue(
          code: 'question.correct_matches.empty',
          message: 'Matching question must define correct_matches.',
          questionId: question.id,
        ),
      );
      return;
    }

    for (final MapEntry<String, String> entry
        in question.correctMatches.entries) {
      if (!promptIds.contains(entry.key)) {
        issues.add(
          QuizValidationIssue(
            code: 'question.correct_matches.invalid_prompt',
            message:
                'Correct match prompt ID "${entry.key}" does not exist in options.',
            questionId: question.id,
            optionId: entry.key,
          ),
        );
      }
      if (!targetIds.contains(entry.value)) {
        issues.add(
          QuizValidationIssue(
            code: 'question.correct_matches.invalid_target',
            message:
                'Correct match target ID "${entry.value}" does not exist in match_targets.',
            questionId: question.id,
            optionId: entry.value,
          ),
        );
      }
    }

    for (final String promptId in promptIds) {
      if (!question.correctMatches.containsKey(promptId)) {
        issues.add(
          QuizValidationIssue(
            code: 'question.correct_matches.missing_prompt',
            message:
                'Matching question is missing a correct match for prompt "$promptId".',
            questionId: question.id,
            optionId: promptId,
          ),
        );
      }
    }
  }

  String _label(String idCodePrefix) {
    return idCodePrefix == 'option' ? 'Option' : 'Match target';
  }
}

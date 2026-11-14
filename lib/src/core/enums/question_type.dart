/// Defines the supported quiz question types.
enum QuestionType {
  /// Exactly one option must be selected.
  singleChoice,

  /// More than one option may be selected.
  multipleChoice,

  /// Boolean true/false question with exactly two options.
  trueFalse,

  /// Match prompts on the left to targets on the right.
  matching;

  /// Parses a wire-format or camelCase type name.
  ///
  /// Returns `null` when [value] is not a recognized question type.
  static QuestionType? tryParse(String value) => switch (value.trim()) {
    'single_choice' || 'singleChoice' => QuestionType.singleChoice,
    'multiple_choice' || 'multipleChoice' => QuestionType.multipleChoice,
    'true_false' || 'trueFalse' => QuestionType.trueFalse,
    'matching' => QuestionType.matching,
    _ => null,
  };

  /// Wire-format name using snake_case.
  String get wireName => switch (this) {
    QuestionType.singleChoice => 'single_choice',
    QuestionType.multipleChoice => 'multiple_choice',
    QuestionType.trueFalse => 'true_false',
    QuestionType.matching => 'matching',
  };
}

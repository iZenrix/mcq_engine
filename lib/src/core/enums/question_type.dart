/// Defines the supported multiple choice question types.
enum QuestionType {
  /// Exactly one option must be selected.
  singleChoice,

  /// More than one option may be selected.
  multipleChoice;

  /// Parses a wire-format or camelCase type name.
  ///
  /// Returns `null` when [value] is not a recognized question type.
  static QuestionType? tryParse(String value) => switch (value.trim()) {
    'single_choice' || 'singleChoice' => QuestionType.singleChoice,
    'multiple_choice' || 'multipleChoice' => QuestionType.multipleChoice,
    _ => null,
  };
}

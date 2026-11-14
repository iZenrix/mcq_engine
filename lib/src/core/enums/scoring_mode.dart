/// Defines how user answers are scored.
enum ScoringMode {
  /// The selected answer set must exactly match the answer key.
  ///
  /// Awards the full question [points] when correct, otherwise `0`.
  exactMatch,

  /// A partially correct answer may receive partial credit.
  ///
  /// The fractional result is multiplied by the question [points].
  partialCredit,

  /// Correct answers award points; incorrect answered questions subtract points.
  ///
  /// Unanswered questions score `0`. Wrong answers score `-points`.
  negativeMarking,
}

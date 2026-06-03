/// Defines how user answers are scored.
enum ScoringMode {
  /// The selected answer set must exactly match the answer key.
  exactMatch,

  /// A partially correct answer may receive partial credit.
  partialCredit,
}

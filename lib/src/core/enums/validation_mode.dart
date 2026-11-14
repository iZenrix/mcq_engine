/// Controls how quiz structure validation is applied.
enum ValidationMode {
  /// Throw [QuizFormatException] when validation fails.
  strict,

  /// Collect validation issues and continue processing.
  soft,

  /// Skip validation entirely.
  none,
}

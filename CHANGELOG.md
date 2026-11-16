# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-11-14

### Added
- Stable `1.0.0` API freeze with documented semantic-versioning policy.
- `ValidationMode` support on JSON and Markdown parsers.
- `QuizAttemptStatus.tryParse`.
- Golden fixture tests against `example/data`.
- Performance smoke test for 1000-question randomize + evaluate.
- Package library documentation overview.
- Advanced Flutter `example/` app with interactive quiz UI for all question types.

### Changed
- Raised CI coverage floor from 50% to 55%.
- JSON object parsing accepts broader `Map` payloads and normalizes keys.

## [0.4.0] - 2026-11-14

### Added
- `QuestionType.trueFalse` with two-option validation.
- `QuestionType.matching` with `matchTargets`, `correctMatches`, and
  `UserAnswer.matchedOptionIds`.
- Markdown matching authoring lines:
  `- promptId: Prompt => targetId: Target`.
- `QuizAttemptSession.answerMatches` helper.

### Changed
- Unknown question types now fail explicitly instead of defaulting to
  `singleChoice`.
- Question JSON `type` serialization uses snake_case wire names.

## [0.3.0] - 2026-11-14

### Added
- Per-question `points` weighting for evaluation scores.
- Quiz/config `passingPercentage` with `EvaluationResult.passed`.
- `ScoringMode.negativeMarking` for incorrect answered questions.
- `ValidationMode` (`strict`, `soft`, `none`) on `QuizEvaluator`.
- `QuizAttemptSession` helper for start → answer → finish workflows.
- Markdown `Points:` and `PassingPercentage:` authoring fields.

## [0.2.0] - 2026-11-14

### Changed
- Raised the minimum Dart SDK constraint to `^3.8.0`.
- Centralized collection equality helpers and enum parsing
  (`QuestionType.tryParse`, `QuizAttemptStatus.parse`).
- Enabled stricter analyzer language modes and additional lints.

### Added
- GitHub Actions CI for format, analyze, and tests on Dart 3.8 and stable.
- Coverage collection with a 50% line-coverage floor and LCOV artifact upload.
- `CONTRIBUTING.md` with local development commands.
- Richer `example/` demo with JSON and Markdown sample quizzes.
- JSON Schema at `schema/quiz.schema.json`.
- README architecture overview and feature table.
- `platforms` and `documentation` metadata in `pubspec.yaml`.

### Fixed
- Completed public API dartdoc coverage for model factories and serializers.

## [0.1.1] - 2026-06-03

### Changed
- Upgraded `meta` and `test` dependency constraints.

### Removed
- Empty placeholder test file.

### Fixed
- Verified analyze, tests, example, and publish dry-run as a maintenance baseline.

## [0.1.0] - 2026-06-03

### Added
- Initial release with immutable quiz models and validation.
- JSON and Markdown quiz parsers.
- Exact-match and partial-credit evaluation.
- Deterministic quiz randomization helpers.
- Quiz attempt serialization models and helpers.

[1.0.0]: https://github.com/iZenrix/mcq_engine/compare/v0.4.0...v1.0.0
[0.4.0]: https://github.com/iZenrix/mcq_engine/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/iZenrix/mcq_engine/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/iZenrix/mcq_engine/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/iZenrix/mcq_engine/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/iZenrix/mcq_engine/releases/tag/v0.1.0

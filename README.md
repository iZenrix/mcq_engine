# mcq_engine

[![CI](https://github.com/iZenrix/mcq_engine/actions/workflows/ci.yml/badge.svg)](https://github.com/iZenrix/mcq_engine/actions/workflows/ci.yml)
[![pub package](https://img.shields.io/pub/v/mcq_engine.svg)](https://pub.dev/packages/mcq_engine)

`mcq_engine` is a Dart-first package for building multiple choice quiz
workflows. It provides immutable quiz models, JSON and Markdown parsers,
structure validation, answer evaluation, deterministic randomization, and
attempt serialization helpers.

## Features

| Area | What you get |
| --- | --- |
| Parsing | JSON maps/strings and a strict Markdown authoring format |
| Question types | `single_choice`, `multiple_choice`, `true_false`, `matching` |
| Validation | Strict or soft validation of IDs, shape, and answer keys |
| Scoring | Exact-match, partial-credit, and negative-marking modes |
| Weights | Per-question `points` and quiz `passing_percentage` |
| Randomization | Deterministic question/option shuffling via seed |
| Attempts | Session helper plus serialize answers/summaries |
| Runtime | Dart CLI, server, Flutter, or any Dart VM |

## Architecture

Typical flow:

```text
JSON / Markdown
      │
      ▼
 Parser ──► Quiz models ──► Validator
                              │
                              ▼
                         Evaluator ──► EvaluationResult
                              ▲
 QuizConfig / Randomizer ─────┘
                              │
                              ▼
                      AttemptSerializer
```

The package is headless: no Flutter widgets are included.

## Installation

Requires Dart `^3.8.0` (Flutter **3.32+**; well-tested with Flutter 3.41/3.44).

```yaml
dependencies:
  mcq_engine: ^1.0.0
```

```dart
import 'package:mcq_engine/mcq_engine.dart';
```

## Quick start

```dart
const parser = JsonQuizParser();

final quiz = parser.parseString('''
{
  "id": "quiz_math_basic",
  "title": "Basic Math Quiz",
  "questions": [
    {
      "id": "q1",
      "type": "single_choice",
      "text": "2 + 2 = ?",
      "options": [
        {"id": "a", "text": "3"},
        {"id": "b", "text": "4"}
      ],
      "correct_option_ids": ["b"],
      "explanation": "2 + 2 equals 4."
    }
  ]
}
''');

final result = const QuizEvaluator().evaluate(
  quiz: quiz,
  answers: [
    UserAnswer(questionId: 'q1', selectedOptionIds: {'b'}),
  ],
);

print('${result.totalScore}/${result.maxScore}');
```

## Markdown usage

```markdown
# Basic Math Quiz
Description: A short arithmetic quiz
Meta:difficulty=easy

## q1
Type: single_choice
Question: 2 + 2 = ?
- [ ] 3
- [x] 4
Explanation: 2 + 2 equals 4.
```

```dart
final quiz = const MarkdownQuizParser().parse(markdownSource);
```

Markdown option IDs for choice questions are generated from option order:
`a`, `b`, `c`, and so on.

### True/false

```markdown
## q_tf
Type: true_false
Question: Dart is null-safe by default.
- [x] True
- [ ] False
```

### Matching

```markdown
## q_match
Type: matching
Question: Match countries to capitals
- france: France => paris: Paris
- japan: Japan => tokyo: Tokyo
```

```dart
session.answerMatches('q_match', {
  'france': 'paris',
  'japan': 'tokyo',
});
```

Unknown question types fail explicitly during JSON/Markdown parsing instead of
silently becoming `single_choice`.

## Validation and scoring

Parsers validate quizzes by default and throw `QuizFormatException` when the
input is invalid. You can also validate manually:

```dart
final issues = const QuizValidator().validate(quiz);
```

Exact-match scoring is the default:

```dart
final exact = const QuizEvaluator().evaluate(quiz: quiz, answers: answers);
```

Use partial credit for multi-select questions that should award fractional
scores, or negative marking when wrong answers should subtract points:

```dart
final partial = const QuizEvaluator().evaluate(
  quiz: quiz,
  answers: answers,
  scoringMode: ScoringMode.partialCredit,
);

final withPenalty = const QuizEvaluator().evaluate(
  quiz: quiz,
  answers: answers,
  scoringMode: ScoringMode.negativeMarking,
);
```

Questions may define `points`, and quizzes may define `passing_percentage`.
`EvaluationResult.passed` is set when a threshold is available.

```dart
final result = const QuizEvaluator().evaluate(
  quiz: quiz, // quiz.passingPercentage = 70
  answers: answers,
);

print(result.passed); // true/false
```

Soft validation collects issues without throwing:

```dart
const evaluator = QuizEvaluator(validationMode: ValidationMode.soft);
final result = evaluator.evaluate(quiz: quiz, answers: answers);
print(result.validationIssues);
```

## Randomization

```dart
final randomized = const QuizRandomizer().randomize(
  quiz: quiz,
  config: const QuizConfig(
    shuffleQuestions: true,
    shuffleOptions: true,
    seed: 42,
  ),
);
```

Correct answer IDs are preserved when options are shuffled, so evaluation still
works against option IDs.

## Attempt session

```dart
final session = QuizAttemptSession.start(
  quiz: quiz,
  attemptId: 'attempt_1',
  config: const QuizConfig(shuffleQuestions: true, seed: 42),
);

session.answerQuestion('q1', {'b'});
final result = session.finish();
print('${result.totalScore}/${result.maxScore} passed=${result.passed}');
```

## Attempt serialization

```dart
final attempt = QuizAttempt(
  id: 'attempt_1',
  quizId: 'quiz_math_basic',
  answers: [
    UserAnswer(questionId: 'q1', selectedOptionIds: {'b'}),
  ],
  startedAt: DateTime.now(),
);

final json = attempt.toJson();
final restored = QuizAttempt.fromJson(json);
```

## Examples and schema

- Flutter UI demo: [`example/`](example/)
- Sample quiz files: [`example/data/`](example/data/)
- JSON Schema for tooling/editors: [`schema/quiz.schema.json`](schema/quiz.schema.json)

```bash
cd example
flutter pub get
flutter run -d macos
```

The package remains headless. The Flutter app is only an advanced consumer
demo for `QuizAttemptSession` and all question types.

## Stability

`mcq_engine` **1.x** is a stable public API:

- Additive features may appear in `1.y.0` releases
- Breaking changes require a new major version
- Unknown question types fail explicitly during parse
- Prefer `ValidationMode` on parsers/evaluator; legacy boolean flags remain

Core package is headless (no widgets in `lib/`). See the Flutter `example/`
app for a UI reference. More in [`CHANGELOG.md`](CHANGELOG.md) and
[`CONTRIBUTING.md`](CONTRIBUTING.md).

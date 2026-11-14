# mcq_engine

[![CI](https://github.com/iZenrix/mcq_engine/actions/workflows/ci.yml/badge.svg)](https://github.com/iZenrix/mcq_engine/actions/workflows/ci.yml)
[![pub package](https://img.shields.io/pub/v/mcq_engine.svg)](https://pub.dev/packages/mcq_engine)

`mcq_engine` is a Dart-first package for building multiple choice quiz
workflows. It provides immutable quiz models, JSON and Markdown parsers,
structure validation, answer evaluation, deterministic randomization, and
attempt serialization helpers.

## Features

- Parse quizzes from JSON maps, JSON strings, or a strict Markdown format.
- Validate question IDs, option IDs, correct answer references, and question
  shape before runtime use.
- Evaluate answers with exact-match or partial-credit scoring.
- Randomize question and option order with optional deterministic seeds.
- Serialize quiz attempts, answer payloads, and evaluation results.
- Use from Dart CLI, server, Flutter, or any other Dart runtime.

## Installation

```yaml
dependencies:
  mcq_engine: ^0.1.1
```

```dart
import 'package:mcq_engine/mcq_engine.dart';
```

## JSON Usage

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

## Markdown Usage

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

Markdown option IDs are generated from the option order: `a`, `b`, `c`, and so
on.

## Validation And Scoring

Parsers validate quizzes by default and throw `QuizFormatException` when the
input is invalid. You can also validate manually:

```dart
final issues = const QuizValidator().validate(quiz);
```

Evaluation supports exact-match scoring by default:

```dart
const evaluator = QuizEvaluator();
final exact = evaluator.evaluate(quiz: quiz, answers: answers);
```

Use partial credit when multiple-choice questions should award a fractional
score for partially correct selections:

```dart
final partial = evaluator.evaluate(
  quiz: quiz,
  answers: answers,
  scoringMode: ScoringMode.partialCredit,
);
```

## Randomization

```dart
final randomized = const QuizRandomizer().randomize(
  quiz,
  config: const QuizConfig(
    shuffleQuestions: true,
    shuffleOptions: true,
    seed: 42,
  ),
);
```

Correct answer IDs are preserved when options are shuffled, so evaluation still
works against option IDs.

## Attempt Serialization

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

## Status

Maintenance release (`0.1.1`). The package focuses on quiz engine behavior and
does not include UI rendering widgets.

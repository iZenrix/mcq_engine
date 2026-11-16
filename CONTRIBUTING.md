# Contributing

Thanks for helping maintain `mcq_engine`.

## Setup

```bash
dart pub get
```

Requires Dart SDK `^3.8.0`. CI verifies `3.8` and `stable`.

## Checks to run locally

```bash
dart format .
dart analyze --fatal-infos
dart test
cd example && flutter analyze && flutter test
```

When changing the quiz JSON shape, update `schema/quiz.schema.json` and the
samples under `example/data/`.

## Coverage

```bash
dart run coverage:test_with_coverage
dart run tool/check_coverage.dart --min 50
```

Current CI floor is **55%** line coverage on `lib/` (regression guard).
The longer-term target is **80%+**.

## API stability

`1.x` follows semantic versioning. Additive changes land in minor releases;
breaking public API changes require a new major version.

Coverage output lives in `coverage/` and is gitignored.

## Pull requests

- Keep changes focused and covered by tests when behavior changes.
- Ensure format, analyze, and tests pass before opening a PR.
- Update `CHANGELOG.md` for user-visible changes.

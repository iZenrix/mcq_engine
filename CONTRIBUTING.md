# Contributing

Thanks for helping maintain `mcq_engine`.

## Setup

```bash
dart pub get
```

Requires a Dart SDK compatible with `pubspec.yaml`
(`>=3.3.0 <4.0.0`). CI currently verifies `3.8` and `stable`.

## Checks to run locally

```bash
dart format .
dart analyze --fatal-infos
dart test
```

## Coverage

```bash
dart run coverage:test_with_coverage
dart run tool/check_coverage.dart --min 50
```

Current CI floor is **50%** line coverage on `lib/` (regression guard).
The longer-term target is **80%+**.

Coverage output lives in `coverage/` and is gitignored.

## Pull requests

- Keep changes focused and covered by tests when behavior changes.
- Ensure format, analyze, and tests pass before opening a PR.
- Update `CHANGELOG.md` for user-visible changes.

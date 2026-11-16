# mcq_engine Flutter example

Interactive demo consumer for `package:mcq_engine`.

## What it shows

1. Load JSON or Markdown quiz fixtures
2. Start a `QuizAttemptSession` with shuffle + scoring mode
3. Answer every question type in a simple UI:
   - single choice / true-false
   - multiple choice
   - matching
4. Finish and review auto-scored results

The package itself stays headless. This app is only an example UI layer.

## Run

From the package root:

```bash
cd example
flutter pub get
flutter run -d macos
# or: flutter run -d chrome
```

## Fixtures

Quiz content lives in `data/`:

- `basic_math.json`
- `basic_math.md`

Those same files are also used by the package golden tests.

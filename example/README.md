# mcq_engine example

Demonstrates the headless quiz workflow:

1. Parse JSON and Markdown quiz files
2. Randomize with a deterministic seed
3. Evaluate answers
4. Build an attempt summary

## Run

From the package root:

```bash
dart run example/main.dart
```

Or from this folder:

```bash
dart pub get
dart run main.dart
```

Sample quiz files live in `data/`.

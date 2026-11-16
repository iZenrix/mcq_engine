/// Headless Dart quiz engine for parsing, validating, evaluating, and
/// randomizing multiple-choice workflows from JSON or Markdown.
///
/// Typical flow:
///
/// 1. Parse with [JsonQuizParser] or [MarkdownQuizParser]
/// 2. Optionally validate with [QuizValidator]
/// 3. Evaluate with [QuizEvaluator] or drive a [QuizAttemptSession]
///
/// This package does not include UI widgets.
library;

export 'src/core/enums/question_type.dart';
export 'src/core/enums/scoring_mode.dart';
export 'src/core/enums/validation_mode.dart';
export 'src/core/errors/quiz_format_exception.dart';
export 'src/core/models/option_item.dart';
export 'src/core/models/question.dart';
export 'src/core/models/quiz.dart';
export 'src/core/models/quiz_attempt.dart';
export 'src/core/models/quiz_attempt_summary.dart';
export 'src/core/models/quiz_config.dart';
export 'src/core/models/user_answer.dart';
export 'src/core/session/quiz_attempt_session.dart';
export 'src/core/validators/quiz_validation_issue.dart';
export 'src/core/validators/quiz_validator.dart';
export 'src/evaluation/evaluation_result.dart';
export 'src/evaluation/question_result.dart';
export 'src/evaluation/quiz_evaluator.dart';
export 'src/parsing/json/json_quiz_parser.dart';
export 'src/parsing/markdown/markdown_quiz_parser.dart';
export 'src/utils/attempt_serializer.dart';
export 'src/utils/collection_utils.dart';
export 'src/utils/quiz_randomizer.dart';

import 'dart:convert';

import '../../core/errors/quiz_format_exception.dart';
import '../../core/models/quiz.dart';
import '../../core/validators/quiz_validator.dart';

/// Parses quiz data from JSON sources.
class JsonQuizParser {
  /// Creates a new [JsonQuizParser].
  const JsonQuizParser({
    this.validator = const QuizValidator(),
    this.validateAfterParsing = true,
  });

  /// Validator used after parsing.
  final QuizValidator validator;

  /// Whether parsed quizzes should be validated automatically.
  final bool validateAfterParsing;

  /// Parses a quiz from a JSON string.
  Quiz parseString(String source) {
    try {
      final Object? decoded = jsonDecode(source);

      if (decoded is! Map<String, dynamic>) {
        throw QuizFormatException(
          message: 'Quiz JSON root must be an object.',
        );
      }

      return parseMap(decoded);
    } on QuizFormatException {
      rethrow;
    } on FormatException catch (error) {
      throw QuizFormatException(
        message: 'Invalid JSON string: ${error.message}',
      );
    } catch (error) {
      throw QuizFormatException(
        message: 'Failed to parse quiz JSON string: $error',
      );
    }
  }

  /// Parses a quiz from a JSON map.
  Quiz parseMap(Map<String, dynamic> json) {
    try {
      final Quiz quiz = Quiz.fromJson(json);

      if (validateAfterParsing) {
        validator.validateOrThrow(quiz);
      }

      return quiz;
    } on QuizFormatException {
      rethrow;
    } catch (error) {
      throw QuizFormatException(
        message: 'Failed to parse quiz JSON map: $error',
      );
    }
  }
}

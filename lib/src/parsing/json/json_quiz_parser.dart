import 'dart:convert';

import '../../core/enums/validation_mode.dart';
import '../../core/errors/quiz_format_exception.dart';
import '../../core/models/quiz.dart';
import '../../core/validators/quiz_validator.dart';

/// Parses quiz data from JSON sources.
class JsonQuizParser {
  /// Creates a new [JsonQuizParser].
  ///
  /// Prefer [validationMode]. Set [validateAfterParsing] to `false` to skip
  /// validation entirely (equivalent to [ValidationMode.none]).
  const JsonQuizParser({
    this.validator = const QuizValidator(),
    this.validationMode = ValidationMode.strict,
    this.validateAfterParsing = true,
  });

  /// Validator used after parsing.
  final QuizValidator validator;

  /// How structural validation is applied after a successful parse.
  final ValidationMode validationMode;

  /// Whether validation runs after parsing.
  ///
  /// When `false`, [validationMode] is ignored and validation is skipped.
  final bool validateAfterParsing;

  /// Parses a quiz from a JSON string.
  Quiz parseString(String source) {
    try {
      final Object? decoded = jsonDecode(source);

      if (decoded is! Map) {
        throw QuizFormatException(message: 'Quiz JSON root must be an object.');
      }

      return parseMap(Map<String, dynamic>.from(decoded));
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
      _applyValidation(quiz);
      return quiz;
    } on QuizFormatException {
      rethrow;
    } catch (error) {
      throw QuizFormatException(
        message: 'Failed to parse quiz JSON map: $error',
      );
    }
  }

  void _applyValidation(Quiz quiz) {
    final ValidationMode effectiveMode = validateAfterParsing
        ? validationMode
        : ValidationMode.none;

    switch (effectiveMode) {
      case ValidationMode.strict:
        validator.validateOrThrow(quiz);
      case ValidationMode.soft:
        validator.validate(quiz);
      case ValidationMode.none:
        break;
    }
  }
}

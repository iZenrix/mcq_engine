import '../../core/enums/question_type.dart';
import '../../core/enums/validation_mode.dart';
import '../../core/errors/quiz_format_exception.dart';
import '../../core/models/option_item.dart';
import '../../core/models/question.dart';
import '../../core/models/quiz.dart';
import '../../core/validators/quiz_validator.dart';

/// Parses quiz data from a strict markdown-based authoring format.
class MarkdownQuizParser {
  /// Creates a new [MarkdownQuizParser].
  ///
  /// Prefer [validationMode]. Set [validateAfterParsing] to `false` to skip
  /// validation entirely (equivalent to [ValidationMode.none]).
  const MarkdownQuizParser({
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

  /// Parses a quiz from markdown content.
  Quiz parse(String source) {
    try {
      final List<String> lines = source
          .replaceAll('\r\n', '\n')
          .replaceAll('\r', '\n')
          .split('\n');

      String? title;
      String? description;
      double? passingPercentage;
      final Map<String, dynamic> metadata = <String, dynamic>{};
      final List<Question> questions = <Question>[];

      int index = 0;

      while (index < lines.length) {
        final String line = lines[index].trim();

        if (line.isEmpty) {
          index++;
          continue;
        }

        if (line.startsWith('# ') && title == null) {
          title = line.substring(2).trim();
          index++;
          continue;
        }

        if (line.startsWith('Description:') && description == null) {
          description = line.substring('Description:'.length).trim();
          index++;
          continue;
        }

        if (line.startsWith('PassingPercentage:')) {
          final String raw = line.substring('PassingPercentage:'.length).trim();
          passingPercentage = double.tryParse(raw);
          if (passingPercentage == null) {
            throw QuizFormatException(
              message:
                  'Invalid PassingPercentage value: "$raw". Expected a number.',
            );
          }
          index++;
          continue;
        }

        if (line.startsWith('Meta:')) {
          final String rawMeta = line.substring('Meta:'.length).trim();
          final int separatorIndex = rawMeta.indexOf('=');
          if (separatorIndex == -1) {
            throw QuizFormatException(
              message: 'Invalid metadata format. Expected Meta:key=value.',
            );
          }

          final String key = rawMeta.substring(0, separatorIndex).trim();
          final String value = rawMeta.substring(separatorIndex + 1).trim();

          if (key.isEmpty) {
            throw QuizFormatException(
              message: 'Metadata key must not be empty.',
            );
          }

          metadata[key] = value;
          index++;
          continue;
        }

        if (line.startsWith('## ')) {
          final _QuestionBlockResult result = _parseQuestionBlock(lines, index);
          questions.add(result.question);
          index = result.nextIndex;
          continue;
        }

        throw QuizFormatException(
          message: 'Unexpected line in markdown: "$line"',
        );
      }

      final Quiz quiz = Quiz(
        title: title,
        description: description,
        metadata: metadata,
        questions: questions,
        passingPercentage: passingPercentage,
      );

      _applyValidation(quiz);

      return quiz;
    } on QuizFormatException {
      rethrow;
    } catch (error) {
      throw QuizFormatException(
        message: 'Failed to parse markdown quiz: $error',
      );
    }
  }

  _QuestionBlockResult _parseQuestionBlock(List<String> lines, int startIndex) {
    final String rawHeader = lines[startIndex].trim();
    final String questionId = rawHeader.substring(3).trim();

    String? typeRaw;
    String? questionText;
    String? explanation;
    double points = 1;
    final List<OptionItem> options = <OptionItem>[];
    final List<OptionItem> matchTargets = <OptionItem>[];
    final Set<String> correctOptionIds = <String>{};
    final Map<String, String> correctMatches = <String, String>{};

    int optionIndex = 0;
    int index = startIndex + 1;

    while (index < lines.length) {
      final String line = lines[index].trim();

      if (line.startsWith('## ')) {
        break;
      }

      if (line.isEmpty) {
        index++;
        continue;
      }

      if (line.startsWith('Type:')) {
        typeRaw = line.substring('Type:'.length).trim();
        index++;
        continue;
      }

      if (line.startsWith('Question:')) {
        questionText = line.substring('Question:'.length).trim();
        index++;
        continue;
      }

      if (line.startsWith('Points:')) {
        final String raw = line.substring('Points:'.length).trim();
        final double? parsedPoints = double.tryParse(raw);
        if (parsedPoints == null) {
          throw QuizFormatException(
            message: 'Invalid Points value: "$raw". Expected a number.',
            questionId: questionId,
          );
        }
        points = parsedPoints;
        index++;
        continue;
      }

      if (line.startsWith('Explanation:')) {
        explanation = line.substring('Explanation:'.length).trim();
        index++;
        continue;
      }

      if (line.startsWith('- [')) {
        final _ParsedOption parsedOption = _parseOptionLine(
          line: line,
          optionIndex: optionIndex,
        );

        options.add(parsedOption.option);
        if (parsedOption.isCorrect) {
          correctOptionIds.add(parsedOption.option.id);
        }

        optionIndex++;
        index++;
        continue;
      }

      final _ParsedMatch? parsedMatch = _tryParseMatchLine(line);
      if (parsedMatch != null) {
        options.add(parsedMatch.prompt);
        matchTargets.add(parsedMatch.target);
        correctMatches[parsedMatch.prompt.id] = parsedMatch.target.id;
        index++;
        continue;
      }

      throw QuizFormatException(
        message: 'Unexpected line inside question block "$questionId": "$line"',
        questionId: questionId,
      );
    }

    final Question question = Question(
      id: questionId,
      type: _parseQuestionType(typeRaw, questionId),
      text: questionText ?? '',
      options: options,
      correctOptionIds: correctOptionIds,
      explanation: explanation,
      points: points,
      matchTargets: matchTargets,
      correctMatches: correctMatches,
    );

    return _QuestionBlockResult(question: question, nextIndex: index);
  }

  _ParsedOption _parseOptionLine({
    required String line,
    required int optionIndex,
  }) {
    final RegExp expression = RegExp(r'^- \[([ xX])\] (.+)$');
    final RegExpMatch? match = expression.firstMatch(line);

    if (match == null) {
      throw QuizFormatException(
        message:
            'Invalid option format: "$line". Expected - [ ] text or - [x] text.',
      );
    }

    final String marker = match.group(1) ?? ' ';
    final String text = (match.group(2) ?? '').trim();
    final String optionId = String.fromCharCode(97 + optionIndex);

    return _ParsedOption(
      option: OptionItem(id: optionId, text: text),
      isCorrect: marker.toLowerCase() == 'x',
    );
  }

  _ParsedMatch? _tryParseMatchLine(String line) {
    final RegExp expression = RegExp(r'^- ([^:]+): (.+?) => ([^:]+): (.+)$');
    final RegExpMatch? match = expression.firstMatch(line);
    if (match == null) {
      return null;
    }

    return _ParsedMatch(
      prompt: OptionItem(
        id: match.group(1)!.trim(),
        text: match.group(2)!.trim(),
      ),
      target: OptionItem(
        id: match.group(3)!.trim(),
        text: match.group(4)!.trim(),
      ),
    );
  }

  QuestionType _parseQuestionType(String? rawType, String questionId) {
    final QuestionType? parsed = QuestionType.tryParse(rawType ?? '');
    if (parsed == null) {
      throw QuizFormatException(
        message:
            'Invalid or missing question type: "$rawType". '
            'Expected one of: single_choice, multiple_choice, '
            'true_false, matching.',
        questionId: questionId,
      );
    }
    return parsed;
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

class _QuestionBlockResult {
  const _QuestionBlockResult({required this.question, required this.nextIndex});

  final Question question;
  final int nextIndex;
}

class _ParsedOption {
  const _ParsedOption({required this.option, required this.isCorrect});

  final OptionItem option;
  final bool isCorrect;
}

class _ParsedMatch {
  const _ParsedMatch({required this.prompt, required this.target});

  final OptionItem prompt;
  final OptionItem target;
}

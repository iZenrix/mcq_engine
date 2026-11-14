import 'package:meta/meta.dart';

import '../../utils/collection_utils.dart';
import '../enums/question_type.dart';
import '../errors/quiz_format_exception.dart';
import 'option_item.dart';

/// Represents a single quiz question.
@immutable
class Question {
  /// Creates a new [Question].
  Question({
    required this.id,
    required this.type,
    required this.text,
    required List<OptionItem> options,
    Set<String> correctOptionIds = const <String>{},
    this.explanation,
    this.points = 1,
    List<OptionItem> matchTargets = const <OptionItem>[],
    Map<String, String> correctMatches = const <String, String>{},
  }) : options = List<OptionItem>.unmodifiable(options),
       correctOptionIds = Set<String>.unmodifiable(correctOptionIds),
       matchTargets = List<OptionItem>.unmodifiable(matchTargets),
       correctMatches = Map<String, String>.unmodifiable(correctMatches);

  /// Creates a [Question] from JSON.
  ///
  /// Throws [QuizFormatException] when [type] is missing or unrecognized.
  factory Question.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawOptions =
        (json['options'] as List<dynamic>? ?? <dynamic>[]);

    final List<OptionItem> parsedOptions = rawOptions
        .map(
          (dynamic item) => OptionItem.fromJson(
            (item as Map<Object?, Object?>).cast<String, dynamic>(),
          ),
        )
        .toList();

    final List<dynamic> rawCorrectIds =
        (json['correct_option_ids'] as List<dynamic>? ?? <dynamic>[]);
    final List<dynamic> rawMatchTargets =
        (json['match_targets'] as List<dynamic>? ?? <dynamic>[]);
    final Map<String, dynamic> rawMatches =
        (json['correct_matches'] as Map<Object?, Object?>? ??
                <Object?, Object?>{})
            .cast<String, dynamic>();

    final String rawType = (json['type'] ?? '').toString();
    final QuestionType? parsedType = QuestionType.tryParse(rawType);
    if (parsedType == null) {
      throw QuizFormatException(
        message:
            'Invalid or missing question type: "$rawType". '
            'Expected one of: single_choice, multiple_choice, '
            'true_false, matching.',
        questionId: json['id']?.toString(),
      );
    }

    return Question(
      id: (json['id'] ?? '').toString(),
      type: parsedType,
      text: (json['text'] ?? '').toString(),
      options: parsedOptions,
      correctOptionIds: rawCorrectIds.map((dynamic e) => e.toString()).toSet(),
      explanation: json['explanation']?.toString(),
      points: (json['points'] as num?)?.toDouble() ?? 1,
      matchTargets: rawMatchTargets
          .map(
            (dynamic item) => OptionItem.fromJson(
              (item as Map<Object?, Object?>).cast<String, dynamic>(),
            ),
          )
          .toList(),
      correctMatches: rawMatches.map(
        (String key, dynamic value) =>
            MapEntry<String, String>(key, value.toString()),
      ),
    );
  }

  /// Unique question identifier.
  final String id;

  /// The question type.
  final QuestionType type;

  /// The visible question text.
  final String text;

  /// Available answer options.
  ///
  /// For [QuestionType.matching], these are the left-side prompts.
  final List<OptionItem> options;

  /// The option IDs that represent the correct answer for choice questions.
  final Set<String> correctOptionIds;

  /// Optional explanation shown after answering.
  final String? explanation;

  /// Score weight for this question. Defaults to `1`.
  final double points;

  /// Right-side targets for [QuestionType.matching] questions.
  final List<OptionItem> matchTargets;

  /// Correct prompt → target mappings for [QuestionType.matching].
  final Map<String, String> correctMatches;

  /// Creates a new [Question] with updated values.
  Question copyWith({
    String? id,
    QuestionType? type,
    String? text,
    List<OptionItem>? options,
    Set<String>? correctOptionIds,
    Object? explanation = _sentinel,
    double? points,
    List<OptionItem>? matchTargets,
    Map<String, String>? correctMatches,
  }) {
    return Question(
      id: id ?? this.id,
      type: type ?? this.type,
      text: text ?? this.text,
      options: options ?? this.options,
      correctOptionIds: correctOptionIds ?? this.correctOptionIds,
      explanation: identical(explanation, _sentinel)
          ? this.explanation
          : explanation as String?,
      points: points ?? this.points,
      matchTargets: matchTargets ?? this.matchTargets,
      correctMatches: correctMatches ?? this.correctMatches,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.wireName,
      'text': text,
      'options': options.map((OptionItem option) => option.toJson()).toList(),
      'correct_option_ids': correctOptionIds.toList(),
      'explanation': explanation,
      'points': points,
      'match_targets': matchTargets
          .map((OptionItem option) => option.toJson())
          .toList(),
      'correct_matches': correctMatches,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is Question &&
        other.id == id &&
        other.type == type &&
        other.text == text &&
        listEqualsByValue(other.options, options) &&
        setEqualsByValue(other.correctOptionIds, correctOptionIds) &&
        other.explanation == explanation &&
        other.points == points &&
        listEqualsByValue(other.matchTargets, matchTargets) &&
        mapEqualsByValue(
          other.correctMatches.cast<String, dynamic>(),
          correctMatches.cast<String, dynamic>(),
        );
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      type,
      text,
      Object.hashAll(options),
      Object.hashAll(correctOptionIds),
      explanation,
      points,
      Object.hashAll(matchTargets),
      Object.hashAll(
        correctMatches.entries.map(
          (MapEntry<String, String> e) => Object.hash(e.key, e.value),
        ),
      ),
    );
  }

  @override
  String toString() {
    return 'Question('
        'id: $id, '
        'type: $type, '
        'text: $text, '
        'options: $options, '
        'correctOptionIds: $correctOptionIds, '
        'explanation: $explanation, '
        'points: $points, '
        'matchTargets: $matchTargets, '
        'correctMatches: $correctMatches'
        ')';
  }
}

const Object _sentinel = Object();

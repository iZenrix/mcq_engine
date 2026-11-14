import 'package:meta/meta.dart';

import '../../utils/collection_utils.dart';
import '../enums/question_type.dart';
import 'option_item.dart';

/// Represents a single multiple choice question.
@immutable
class Question {
  /// Creates a new [Question].
  Question({
    required this.id,
    required this.type,
    required this.text,
    required List<OptionItem> options,
    required Set<String> correctOptionIds,
    this.explanation,
    this.points = 1,
  }) : options = List<OptionItem>.unmodifiable(options),
       correctOptionIds = Set<String>.unmodifiable(correctOptionIds);

  /// Creates a [Question] from JSON.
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

    return Question(
      id: (json['id'] ?? '').toString(),
      type:
          QuestionType.tryParse((json['type'] ?? '').toString()) ??
          QuestionType.singleChoice,
      text: (json['text'] ?? '').toString(),
      options: parsedOptions,
      correctOptionIds: rawCorrectIds.map((dynamic e) => e.toString()).toSet(),
      explanation: json['explanation']?.toString(),
      points: (json['points'] as num?)?.toDouble() ?? 1,
    );
  }

  /// Unique question identifier.
  final String id;

  /// The question type.
  final QuestionType type;

  /// The visible question text.
  final String text;

  /// Available answer options.
  final List<OptionItem> options;

  /// The option IDs that represent the correct answer.
  final Set<String> correctOptionIds;

  /// Optional explanation shown after answering.
  final String? explanation;

  /// Score weight for this question. Defaults to `1`.
  final double points;

  /// Creates a new [Question] with updated values.
  Question copyWith({
    String? id,
    QuestionType? type,
    String? text,
    List<OptionItem>? options,
    Set<String>? correctOptionIds,
    Object? explanation = _sentinel,
    double? points,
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
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'text': text,
      'options': options.map((OptionItem option) => option.toJson()).toList(),
      'correct_option_ids': correctOptionIds.toList(),
      'explanation': explanation,
      'points': points,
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
        other.points == points;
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
        'points: $points'
        ')';
  }
}

const Object _sentinel = Object();

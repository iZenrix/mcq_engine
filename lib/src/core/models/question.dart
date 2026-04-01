import 'dart:collection';

import 'package:meta/meta.dart';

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
  })  : options = List<OptionItem>.unmodifiable(options),
        correctOptionIds = Set<String>.unmodifiable(correctOptionIds);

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

  /// Creates a new [Question] with updated values.
  Question copyWith({
    String? id,
    QuestionType? type,
    String? text,
    List<OptionItem>? options,
    Set<String>? correctOptionIds,
    Object? explanation = _sentinel,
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
    };
  }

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
      type: _parseQuestionType((json['type'] ?? '').toString()),
      text: (json['text'] ?? '').toString(),
      options: parsedOptions,
      correctOptionIds: rawCorrectIds.map((dynamic e) => e.toString()).toSet(),
      explanation: json['explanation']?.toString(),
    );
  }

  static QuestionType _parseQuestionType(String value) {
    switch (value) {
      case 'singleChoice':
      case 'single_choice':
        return QuestionType.singleChoice;
      case 'multipleChoice':
      case 'multiple_choice':
        return QuestionType.multipleChoice;
      default:
        return QuestionType.singleChoice;
    }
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
        _listEquals(other.options, options) &&
        _setEquals(other.correctOptionIds, correctOptionIds) &&
        other.explanation == explanation;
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
        'explanation: $explanation'
        ')';
  }
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
      return false;
    }
  }
  return true;
}

bool _setEquals<T>(Set<T> a, Set<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (final T item in a) {
    if (!b.contains(item)) {
      return false;
    }
  }
  return true;
}

const Object _sentinel = Object();

import 'package:meta/meta.dart';

import '../../utils/collection_utils.dart';
import 'question.dart';

/// Represents a full quiz containing multiple questions.
@immutable
class Quiz {
  /// Creates a new [Quiz].
  Quiz({
    this.id,
    this.title,
    required List<Question> questions,
    this.description,
    this.metadata = const <String, dynamic>{},
    this.passingPercentage,
  }) : questions = List<Question>.unmodifiable(questions);

  /// Creates a [Quiz] from JSON.
  factory Quiz.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawQuestions =
        (json['questions'] as List<dynamic>? ?? <dynamic>[]);

    return Quiz(
      id: json['id']?.toString(),
      title: json['title']?.toString(),
      description: json['description']?.toString(),
      questions: rawQuestions
          .map(
            (dynamic item) => Question.fromJson(
              (item as Map<Object?, Object?>).cast<String, dynamic>(),
            ),
          )
          .toList(),
      metadata:
          (json['metadata'] as Map<Object?, Object?>? ?? <Object?, Object?>{})
              .cast<String, dynamic>(),
      passingPercentage: (json['passing_percentage'] as num?)?.toDouble(),
    );
  }

  /// Optional quiz identifier.
  final String? id;

  /// Optional title.
  final String? title;

  /// Optional description.
  final String? description;

  /// The list of questions in this quiz.
  final List<Question> questions;

  /// Optional metadata for future extensibility.
  final Map<String, dynamic> metadata;

  /// Optional passing threshold as a percentage in the range `0..100`.
  ///
  /// When set, [EvaluationResult.passed] is computed against this value unless
  /// an override is provided at evaluation time.
  final double? passingPercentage;

  /// Creates a new [Quiz] with updated values.
  Quiz copyWith({
    Object? id = _sentinel,
    Object? title = _sentinel,
    Object? description = _sentinel,
    List<Question>? questions,
    Map<String, dynamic>? metadata,
    Object? passingPercentage = _sentinel,
  }) {
    return Quiz(
      id: identical(id, _sentinel) ? this.id : id as String?,
      title: identical(title, _sentinel) ? this.title : title as String?,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
      questions: questions ?? this.questions,
      metadata: metadata ?? this.metadata,
      passingPercentage: identical(passingPercentage, _sentinel)
          ? this.passingPercentage
          : passingPercentage as double?,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'questions': questions.map((Question q) => q.toJson()).toList(),
      'metadata': metadata,
      'passing_percentage': passingPercentage,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is Quiz &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        listEqualsByValue(other.questions, questions) &&
        mapEqualsByValue(other.metadata, metadata) &&
        other.passingPercentage == passingPercentage;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      Object.hashAll(questions),
      Object.hashAll(
        metadata.entries.map((MapEntry<String, dynamic> e) {
          return Object.hash(e.key, e.value);
        }),
      ),
      passingPercentage,
    );
  }

  @override
  String toString() {
    return 'Quiz('
        'id: $id, '
        'title: $title, '
        'description: $description, '
        'questions: $questions, '
        'metadata: $metadata, '
        'passingPercentage: $passingPercentage'
        ')';
  }
}

const Object _sentinel = Object();

import 'package:meta/meta.dart';

import 'user_answer.dart';

/// Represents a user's in-progress or submitted quiz attempt.
@immutable
class QuizAttempt {
  /// Creates a new [QuizAttempt].
  QuizAttempt({
    required this.id,
    required this.quizId,
    required List<UserAnswer> answers,
    required this.startedAt,
    this.submittedAt,
    this.status = QuizAttemptStatus.draft,
    this.metadata = const <String, dynamic>{},
  }) : answers = List<UserAnswer>.unmodifiable(answers);

  /// Creates a [QuizAttempt] from JSON.
  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawAnswers =
        (json['answers'] as List<dynamic>? ?? <dynamic>[]);

    return QuizAttempt(
      id: (json['id'] ?? '').toString(),
      quizId: (json['quiz_id'] ?? '').toString(),
      answers: rawAnswers
          .map(
            (dynamic item) => UserAnswer.fromJson(
              (item as Map<Object?, Object?>).cast<String, dynamic>(),
            ),
          )
          .toList(),
      startedAt: DateTime.parse(
        (json['started_at'] ?? DateTime.now().toIso8601String()).toString(),
      ),
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'].toString()),
      status: _parseAttemptStatus((json['status'] ?? 'draft').toString()),
      metadata:
          (json['metadata'] as Map<Object?, Object?>? ?? <Object?, Object?>{})
              .cast<String, dynamic>(),
    );
  }

  /// Unique attempt identifier.
  final String id;

  /// Target quiz identifier.
  final String quizId;

  /// Current user answers.
  final List<UserAnswer> answers;

  /// When the attempt started.
  final DateTime startedAt;

  /// When the attempt was submitted, if any.
  final DateTime? submittedAt;

  /// Attempt lifecycle status.
  final QuizAttemptStatus status;

  /// Flexible metadata container.
  final Map<String, dynamic> metadata;

  /// Whether this attempt has been submitted.
  bool get isSubmitted => status == QuizAttemptStatus.submitted;

  /// Creates a new [QuizAttempt] with updated values.
  QuizAttempt copyWith({
    String? id,
    String? quizId,
    List<UserAnswer>? answers,
    DateTime? startedAt,
    Object? submittedAt = _sentinel,
    QuizAttemptStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return QuizAttempt(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      answers: answers ?? this.answers,
      startedAt: startedAt ?? this.startedAt,
      submittedAt: identical(submittedAt, _sentinel)
          ? this.submittedAt
          : submittedAt as DateTime?,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'quiz_id': quizId,
      'answers': answers.map((UserAnswer item) => item.toJson()).toList(),
      'started_at': startedAt.toIso8601String(),
      'submitted_at': submittedAt?.toIso8601String(),
      'status': status.name,
      'metadata': metadata,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is QuizAttempt &&
        other.id == id &&
        other.quizId == quizId &&
        _listEquals(other.answers, answers) &&
        other.startedAt == startedAt &&
        other.submittedAt == submittedAt &&
        other.status == status &&
        _mapEquals(other.metadata, metadata);
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      quizId,
      Object.hashAll(answers),
      startedAt,
      submittedAt,
      status,
      Object.hashAll(
        metadata.entries.map((MapEntry<String, dynamic> e) {
          return Object.hash(e.key, e.value);
        }),
      ),
    );
  }

  @override
  String toString() {
    return 'QuizAttempt('
        'id: $id, '
        'quizId: $quizId, '
        'answers: $answers, '
        'startedAt: $startedAt, '
        'submittedAt: $submittedAt, '
        'status: $status, '
        'metadata: $metadata'
        ')';
  }
}

/// Represents attempt lifecycle status.
enum QuizAttemptStatus {
  draft,
  submitted,
}

QuizAttemptStatus _parseAttemptStatus(String value) {
  switch (value) {
    case 'draft':
      return QuizAttemptStatus.draft;
    case 'submitted':
      return QuizAttemptStatus.submitted;
    default:
      return QuizAttemptStatus.draft;
  }
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (int index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
      return false;
    }
  }
  return true;
}

bool _mapEquals(Map<String, dynamic> a, Map<String, dynamic> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (final MapEntry<String, dynamic> entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

const Object _sentinel = Object();

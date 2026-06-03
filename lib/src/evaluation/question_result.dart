import 'package:meta/meta.dart';

/// Represents the evaluation result for a single question.
@immutable
class QuestionResult {
  /// Creates a new [QuestionResult].
  QuestionResult({
    required this.questionId,
    required this.isCorrect,
    required this.isAnswered,
    required Set<String> selectedOptionIds,
    required Set<String> correctOptionIds,
    required this.score,
    required this.maxScore,
  })  : selectedOptionIds = Set<String>.unmodifiable(selectedOptionIds),
        correctOptionIds = Set<String>.unmodifiable(correctOptionIds);

  /// Creates a [QuestionResult] from JSON.
  factory QuestionResult.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawSelected =
        (json['selected_option_ids'] as List<dynamic>? ?? <dynamic>[]);
    final List<dynamic> rawCorrect =
        (json['correct_option_ids'] as List<dynamic>? ?? <dynamic>[]);

    return QuestionResult(
      questionId: (json['question_id'] ?? '').toString(),
      isCorrect: json['is_correct'] == true,
      isAnswered: json['is_answered'] == true,
      selectedOptionIds: rawSelected.map((dynamic e) => e.toString()).toSet(),
      correctOptionIds: rawCorrect.map((dynamic e) => e.toString()).toSet(),
      score: (json['score'] as num?)?.toDouble() ?? 0,
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 1,
    );
  }

  /// The evaluated question ID.
  final String questionId;

  /// Whether the answer is correct.
  final bool isCorrect;

  /// Whether the user answered this question.
  final bool isAnswered;

  /// The user-selected option IDs.
  final Set<String> selectedOptionIds;

  /// The correct option IDs.
  final Set<String> correctOptionIds;

  /// The awarded score for this question.
  final double score;

  /// The maximum possible score for this question.
  final double maxScore;

  /// Whether the question was left unanswered.
  bool get isUnanswered => !isAnswered;

  /// Creates a new [QuestionResult] with updated values.
  QuestionResult copyWith({
    String? questionId,
    bool? isCorrect,
    bool? isAnswered,
    Set<String>? selectedOptionIds,
    Set<String>? correctOptionIds,
    double? score,
    double? maxScore,
  }) {
    return QuestionResult(
      questionId: questionId ?? this.questionId,
      isCorrect: isCorrect ?? this.isCorrect,
      isAnswered: isAnswered ?? this.isAnswered,
      selectedOptionIds: selectedOptionIds ?? this.selectedOptionIds,
      correctOptionIds: correctOptionIds ?? this.correctOptionIds,
      score: score ?? this.score,
      maxScore: maxScore ?? this.maxScore,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'question_id': questionId,
      'is_correct': isCorrect,
      'is_answered': isAnswered,
      'selected_option_ids': selectedOptionIds.toList(),
      'correct_option_ids': correctOptionIds.toList(),
      'score': score,
      'max_score': maxScore,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is QuestionResult &&
        other.questionId == questionId &&
        other.isCorrect == isCorrect &&
        other.isAnswered == isAnswered &&
        _setEquals(other.selectedOptionIds, selectedOptionIds) &&
        _setEquals(other.correctOptionIds, correctOptionIds) &&
        other.score == score &&
        other.maxScore == maxScore;
  }

  @override
  int get hashCode {
    return Object.hash(
      questionId,
      isCorrect,
      isAnswered,
      Object.hashAll(selectedOptionIds),
      Object.hashAll(correctOptionIds),
      score,
      maxScore,
    );
  }

  @override
  String toString() {
    return 'QuestionResult('
        'questionId: $questionId, '
        'isCorrect: $isCorrect, '
        'isAnswered: $isAnswered, '
        'selectedOptionIds: $selectedOptionIds, '
        'correctOptionIds: $correctOptionIds, '
        'score: $score, '
        'maxScore: $maxScore'
        ')';
  }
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

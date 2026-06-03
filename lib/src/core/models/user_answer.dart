import 'package:meta/meta.dart';

/// Represents a user's answer for a single question.
@immutable
class UserAnswer {
  /// Creates a new [UserAnswer].
  UserAnswer({
    required this.questionId,
    required Set<String> selectedOptionIds,
  }) : selectedOptionIds = Set<String>.unmodifiable(selectedOptionIds);

  /// Creates a [UserAnswer] from JSON.
  factory UserAnswer.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawIds =
        (json['selected_option_ids'] as List<dynamic>? ?? <dynamic>[]);

    return UserAnswer(
      questionId: (json['question_id'] ?? '').toString(),
      selectedOptionIds: rawIds.map((dynamic e) => e.toString()).toSet(),
    );
  }

  /// The target question ID.
  final String questionId;

  /// The selected option IDs.
  final Set<String> selectedOptionIds;

  /// Creates a new [UserAnswer] with updated values.
  UserAnswer copyWith({
    String? questionId,
    Set<String>? selectedOptionIds,
  }) {
    return UserAnswer(
      questionId: questionId ?? this.questionId,
      selectedOptionIds: selectedOptionIds ?? this.selectedOptionIds,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'question_id': questionId,
      'selected_option_ids': selectedOptionIds.toList(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is UserAnswer &&
        other.questionId == questionId &&
        _setEquals(other.selectedOptionIds, selectedOptionIds);
  }

  @override
  int get hashCode =>
      Object.hash(questionId, Object.hashAll(selectedOptionIds));

  @override
  String toString() {
    return 'UserAnswer(questionId: $questionId, selectedOptionIds: $selectedOptionIds)';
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

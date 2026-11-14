import 'package:meta/meta.dart';

import '../../utils/collection_utils.dart';

/// Represents a user's answer for a single question.
@immutable
class UserAnswer {
  /// Creates a new [UserAnswer].
  UserAnswer({
    required this.questionId,
    Set<String> selectedOptionIds = const <String>{},
    Map<String, String> matchedOptionIds = const <String, String>{},
  }) : selectedOptionIds = Set<String>.unmodifiable(selectedOptionIds),
       matchedOptionIds = Map<String, String>.unmodifiable(matchedOptionIds);

  /// Creates a [UserAnswer] from JSON.
  factory UserAnswer.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawIds =
        (json['selected_option_ids'] as List<dynamic>? ?? <dynamic>[]);
    final Map<String, dynamic> rawMatches =
        (json['matched_option_ids'] as Map<Object?, Object?>? ??
                <Object?, Object?>{})
            .cast<String, dynamic>();

    return UserAnswer(
      questionId: (json['question_id'] ?? '').toString(),
      selectedOptionIds: rawIds.map((dynamic e) => e.toString()).toSet(),
      matchedOptionIds: rawMatches.map(
        (String key, dynamic value) =>
            MapEntry<String, String>(key, value.toString()),
      ),
    );
  }

  /// The target question ID.
  final String questionId;

  /// The selected option IDs for choice-style questions.
  final Set<String> selectedOptionIds;

  /// Prompt → target mappings for [QuestionType.matching] questions.
  final Map<String, String> matchedOptionIds;

  /// Whether this answer contains any selection.
  bool get isAnswered =>
      selectedOptionIds.isNotEmpty || matchedOptionIds.isNotEmpty;

  /// Creates a new [UserAnswer] with updated values.
  UserAnswer copyWith({
    String? questionId,
    Set<String>? selectedOptionIds,
    Map<String, String>? matchedOptionIds,
  }) {
    return UserAnswer(
      questionId: questionId ?? this.questionId,
      selectedOptionIds: selectedOptionIds ?? this.selectedOptionIds,
      matchedOptionIds: matchedOptionIds ?? this.matchedOptionIds,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'question_id': questionId,
      'selected_option_ids': selectedOptionIds.toList(),
      'matched_option_ids': matchedOptionIds,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is UserAnswer &&
        other.questionId == questionId &&
        setEqualsByValue(other.selectedOptionIds, selectedOptionIds) &&
        mapEqualsByValue(
          other.matchedOptionIds.cast<String, dynamic>(),
          matchedOptionIds.cast<String, dynamic>(),
        );
  }

  @override
  int get hashCode => Object.hash(
    questionId,
    Object.hashAll(selectedOptionIds),
    Object.hashAll(
      matchedOptionIds.entries.map(
        (MapEntry<String, String> e) => Object.hash(e.key, e.value),
      ),
    ),
  );

  @override
  String toString() {
    return 'UserAnswer('
        'questionId: $questionId, '
        'selectedOptionIds: $selectedOptionIds, '
        'matchedOptionIds: $matchedOptionIds'
        ')';
  }
}

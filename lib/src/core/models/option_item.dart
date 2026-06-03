import 'package:meta/meta.dart';

/// Represents a single answer option in a question.
@immutable
class OptionItem {
  /// Creates a new option item.
  const OptionItem({
    required this.id,
    required this.text,
  });

  /// Creates an [OptionItem] from JSON.
  factory OptionItem.fromJson(Map<String, dynamic> json) {
    return OptionItem(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
    );
  }

  /// Unique option identifier.
  final String id;

  /// Visible option label.
  final String text;

  /// Creates a new [OptionItem] with updated values.
  OptionItem copyWith({
    String? id,
    String? text,
  }) {
    return OptionItem(
      id: id ?? this.id,
      text: text ?? this.text,
    );
  }

  /// Converts this model into a JSON map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is OptionItem && other.id == id && other.text == text;
  }

  @override
  int get hashCode => Object.hash(id, text);

  @override
  String toString() {
    return 'OptionItem(id: $id, text: $text)';
  }
}

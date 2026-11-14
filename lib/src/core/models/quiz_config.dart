import 'package:meta/meta.dart';

/// Runtime behavior configuration for quiz processing.
@immutable
class QuizConfig {
  /// Creates a new [QuizConfig].
  const QuizConfig({
    this.shuffleQuestions = false,
    this.shuffleOptions = false,
    this.seed,
    this.passingPercentage,
  });

  /// Creates a [QuizConfig] from JSON.
  factory QuizConfig.fromJson(Map<String, dynamic> json) {
    return QuizConfig(
      shuffleQuestions: json['shuffle_questions'] == true,
      shuffleOptions: json['shuffle_options'] == true,
      seed: (json['seed'] as num?)?.toInt(),
      passingPercentage: (json['passing_percentage'] as num?)?.toDouble(),
    );
  }

  /// Whether question order should be randomized.
  final bool shuffleQuestions;

  /// Whether option order inside each question should be randomized.
  final bool shuffleOptions;

  /// Optional deterministic random seed.
  final int? seed;

  /// Optional passing threshold override as a percentage (`0..100`).
  final double? passingPercentage;

  /// Creates a new [QuizConfig] with updated values.
  QuizConfig copyWith({
    bool? shuffleQuestions,
    bool? shuffleOptions,
    Object? seed = _sentinel,
    Object? passingPercentage = _sentinel,
  }) {
    return QuizConfig(
      shuffleQuestions: shuffleQuestions ?? this.shuffleQuestions,
      shuffleOptions: shuffleOptions ?? this.shuffleOptions,
      seed: identical(seed, _sentinel) ? this.seed : seed as int?,
      passingPercentage: identical(passingPercentage, _sentinel)
          ? this.passingPercentage
          : passingPercentage as double?,
    );
  }

  /// Converts this model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'shuffle_questions': shuffleQuestions,
      'shuffle_options': shuffleOptions,
      'seed': seed,
      'passing_percentage': passingPercentage,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is QuizConfig &&
        other.shuffleQuestions == shuffleQuestions &&
        other.shuffleOptions == shuffleOptions &&
        other.seed == seed &&
        other.passingPercentage == passingPercentage;
  }

  @override
  int get hashCode =>
      Object.hash(shuffleQuestions, shuffleOptions, seed, passingPercentage);

  @override
  String toString() {
    return 'QuizConfig('
        'shuffleQuestions: $shuffleQuestions, '
        'shuffleOptions: $shuffleOptions, '
        'seed: $seed, '
        'passingPercentage: $passingPercentage'
        ')';
  }
}

const Object _sentinel = Object();

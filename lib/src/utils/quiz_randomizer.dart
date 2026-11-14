import 'dart:math';

import '../core/models/question.dart';
import '../core/models/quiz.dart';
import '../core/models/quiz_config.dart';

/// Utility for producing randomized quiz copies.
class QuizRandomizer {
  /// Creates a new [QuizRandomizer].
  const QuizRandomizer();

  /// Returns a randomized copy of [quiz] according to [config].
  Quiz randomize({required Quiz quiz, required QuizConfig config}) {
    if (!config.shuffleQuestions && !config.shuffleOptions) {
      return quiz;
    }

    final Random random = config.seed == null ? Random() : Random(config.seed);

    List<Question> questions = List<Question>.from(quiz.questions);

    if (config.shuffleOptions) {
      questions = questions
          .map(
            (Question question) =>
                _shuffleQuestionOptions(question: question, random: random),
          )
          .toList();
    }

    if (config.shuffleQuestions) {
      questions = _shuffledList(questions, random);
    }

    return quiz.copyWith(questions: questions);
  }

  Question _shuffleQuestionOptions({
    required Question question,
    required Random random,
  }) {
    return question.copyWith(
      options: _shuffledList(question.options, random),
      matchTargets: question.matchTargets.isEmpty
          ? question.matchTargets
          : _shuffledList(question.matchTargets, random),
    );
  }

  List<T> _shuffledList<T>(List<T> source, Random random) {
    final List<T> copy = List<T>.from(source);

    for (int i = copy.length - 1; i > 0; i--) {
      final int j = random.nextInt(i + 1);
      final T temp = copy[i];
      copy[i] = copy[j];
      copy[j] = temp;
    }

    return copy;
  }
}

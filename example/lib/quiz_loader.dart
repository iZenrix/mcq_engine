import 'package:flutter/services.dart';
import 'package:mcq_engine/mcq_engine.dart';

/// Loads bundled quiz fixtures for the Flutter demo.
class QuizLoader {
  const QuizLoader();

  Future<Quiz> loadJsonFixture() async {
    final String source = await rootBundle.loadString('data/basic_math.json');
    return const JsonQuizParser().parseString(source);
  }

  Future<Quiz> loadMarkdownFixture() async {
    final String source = await rootBundle.loadString('data/basic_math.md');
    return const MarkdownQuizParser().parse(source);
  }
}

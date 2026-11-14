import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('MarkdownQuizParser', () {
    const MarkdownQuizParser parser = MarkdownQuizParser();

    test('parses valid markdown quiz', () {
      const String source = '''
# Basic Math Quiz

Description: Simple arithmetic quiz
PassingPercentage: 75
Meta:difficulty=easy
Meta:category=math

## q1
Type: single_choice
Question: 2 + 2 = ?
Points: 2

- [ ] 3
- [x] 4
- [ ] 5

Explanation: 2 + 2 equals 4

## q2
Type: multiple_choice
Question: Select prime numbers

- [x] 2
- [x] 3
- [ ] 4
''';

      final Quiz quiz = parser.parse(source);

      expect(quiz.title, 'Basic Math Quiz');
      expect(quiz.description, 'Simple arithmetic quiz');
      expect(quiz.passingPercentage, 75);
      expect(quiz.metadata['difficulty'], 'easy');
      expect(quiz.metadata['category'], 'math');
      expect(quiz.questions.length, 2);
      expect(quiz.questions.first.id, 'q1');
      expect(quiz.questions.first.points, 2);
      expect(quiz.questions.first.correctOptionIds, <String>{'b'});
      expect(quiz.questions[1].correctOptionIds, <String>{'a', 'b'});
      expect(quiz.questions[1].points, 1);
    });

    test('throws on invalid metadata format', () {
      const String source = '''
# Broken Quiz
Meta:difficulty
''';

      expect(() => parser.parse(source), throwsA(isA<QuizFormatException>()));
    });

    test('throws on invalid option format', () {
      const String source = '''
# Broken Quiz

## q1
Type: single_choice
Question: 2 + 2 = ?

- [] 4
- [ ] 3
''';

      expect(() => parser.parse(source), throwsA(isA<QuizFormatException>()));
    });

    test('throws on invalid question type', () {
      const String source = '''
# Broken Quiz

## q1
Type: essay
Question: 2 + 2 = ?

- [ ] 3
- [x] 4
''';

      expect(() => parser.parse(source), throwsA(isA<QuizFormatException>()));
    });

    test('supports disabling validation after parsing', () {
      const MarkdownQuizParser looseParser = MarkdownQuizParser(
        validateAfterParsing: false,
      );

      const String source = '''
# Loose Quiz

## q1
Type: single_choice
Question:

- [x] Only one option
''';

      final Quiz quiz = looseParser.parse(source);
      expect(quiz.questions.length, 1);
    });
  });
}

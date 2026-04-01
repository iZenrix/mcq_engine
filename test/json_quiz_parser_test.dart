import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('JsonQuizParser', () {
    const JsonQuizParser parser = JsonQuizParser();

    test('parses valid quiz from json string', () {
      const String source = '''
      {
        "id": "quiz_1",
        "title": "Basic Quiz",
        "questions": [
          {
            "id": "q1",
            "type": "single_choice",
            "text": "2 + 2 = ?",
            "options": [
              {"id": "a", "text": "3"},
              {"id": "b", "text": "4"}
            ],
            "correct_option_ids": ["b"]
          }
        ]
      }
      ''';

      final Quiz quiz = parser.parseString(source);

      expect(quiz.id, 'quiz_1');
      expect(quiz.title, 'Basic Quiz');
      expect(quiz.questions.length, 1);
      expect(quiz.questions.first.id, 'q1');
    });

    test('parses valid quiz from map', () {
      final Map<String, dynamic> data = <String, dynamic>{
        'title': 'Basic Quiz',
        'questions': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'q1',
            'type': 'single_choice',
            'text': '2 + 2 = ?',
            'options': <Map<String, dynamic>>[
              <String, dynamic>{'id': 'a', 'text': '3'},
              <String, dynamic>{'id': 'b', 'text': '4'},
            ],
            'correct_option_ids': <String>['b'],
          },
        ],
      };

      final Quiz quiz = parser.parseMap(data);

      expect(quiz.title, 'Basic Quiz');
      expect(quiz.questions.first.correctOptionIds, <String>{'b'});
    });

    test('throws when json string is malformed', () {
      const String source = '{"title": "Broken Quiz",';

      expect(
            () => parser.parseString(source),
        throwsA(isA<QuizFormatException>()),
      );
    });

    test('throws when json root is not an object', () {
      const String source = '[1, 2, 3]';

      expect(
            () => parser.parseString(source),
        throwsA(
          isA<QuizFormatException>().having(
                (QuizFormatException e) => e.message,
            'message',
            contains('root must be an object'),
          ),
        ),
      );
    });

    test('throws when parsed quiz is invalid', () {
      final Map<String, dynamic> data = <String, dynamic>{
        'title': 'Invalid Quiz',
        'questions': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'q1',
            'type': 'single_choice',
            'text': '',
            'options': <Map<String, dynamic>>[
              <String, dynamic>{'id': 'a', 'text': 'Only one option'},
            ],
            'correct_option_ids': <String>['missing'],
          },
        ],
      };

      expect(
            () => parser.parseMap(data),
        throwsA(isA<QuizFormatException>()),
      );
    });

    test('supports disabling validation after parsing', () {
      const JsonQuizParser looseParser = JsonQuizParser(
        validateAfterParsing: false,
      );

      final Map<String, dynamic> data = <String, dynamic>{
        'title': 'Loose Quiz',
        'questions': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'q1',
            'type': 'single_choice',
            'text': '',
            'options': <Map<String, dynamic>>[
              <String, dynamic>{'id': 'a', 'text': 'Only one option'},
            ],
            'correct_option_ids': <String>['missing'],
          },
        ],
      };

      final Quiz quiz = looseParser.parseMap(data);
      expect(quiz.questions.length, 1);
    });
  });
}

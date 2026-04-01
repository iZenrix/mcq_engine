import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('OptionItem', () {
    test('supports equality and json serialization', () {
      const OptionItem option = OptionItem(id: 'a', text: 'Option A');

      expect(option.toJson(), <String, dynamic>{
        'id': 'a',
        'text': 'Option A',
      });

      expect(OptionItem.fromJson(option.toJson()), option);
    });
  });

  group('Question', () {
    test('stores immutable option and answer data', () {
      final Question question = Question(
        id: 'q1',
        type: QuestionType.singleChoice,
        text: '2 + 2 = ?',
        options: <OptionItem>[
          const OptionItem(id: 'a', text: '3'),
          const OptionItem(id: 'b', text: '4'),
        ],
        correctOptionIds: <String>{'b'},
        explanation: '2 + 2 equals 4',
      );

      expect(question.correctOptionIds, <String>{'b'});
      expect(question.options.length, 2);
    });

    test('supports json serialization', () {
      final Question question = Question(
        id: 'q1',
        type: QuestionType.singleChoice,
        text: '2 + 2 = ?',
        options: <OptionItem>[
          const OptionItem(id: 'a', text: '3'),
          const OptionItem(id: 'b', text: '4'),
        ],
        correctOptionIds: <String>{'b'},
      );

      final Question restored = Question.fromJson(question.toJson());
      expect(restored, question);
    });
  });

  group('Quiz', () {
    test('supports nested serialization', () {
      final Quiz quiz = Quiz(
        id: 'quiz_1',
        title: 'Math Quiz',
        questions: <Question>[
          Question(
            id: 'q1',
            type: QuestionType.singleChoice,
            text: '2 + 2 = ?',
            options: <OptionItem>[
              const OptionItem(id: 'a', text: '3'),
              const OptionItem(id: 'b', text: '4'),
            ],
            correctOptionIds: <String>{'b'},
          ),
        ],
      );

      final Quiz restored = Quiz.fromJson(quiz.toJson());
      expect(restored, quiz);
    });
  });

  group('UserAnswer', () {
    test('supports equality and json serialization', () {
      final UserAnswer answer = UserAnswer(
        questionId: 'q1',
        selectedOptionIds: <String>{'b'},
      );

      final UserAnswer restored = UserAnswer.fromJson(answer.toJson());
      expect(restored, answer);
    });
  });
}

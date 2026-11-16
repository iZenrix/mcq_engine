import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('OptionItem', () {
    test('supports equality and json serialization', () {
      const OptionItem option = OptionItem(id: 'a', text: 'Option A');

      expect(option.toJson(), <String, dynamic>{'id': 'a', 'text': 'Option A'});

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

  group('QuestionType', () {
    test('tryParse accepts snake_case and camelCase names', () {
      expect(QuestionType.tryParse('single_choice'), QuestionType.singleChoice);
      expect(QuestionType.tryParse('singleChoice'), QuestionType.singleChoice);
      expect(
        QuestionType.tryParse('multiple_choice'),
        QuestionType.multipleChoice,
      );
      expect(
        QuestionType.tryParse('multipleChoice'),
        QuestionType.multipleChoice,
      );
      expect(QuestionType.tryParse('true_false'), QuestionType.trueFalse);
      expect(QuestionType.tryParse('matching'), QuestionType.matching);
      expect(QuestionType.tryParse('unknown'), isNull);
    });
  });

  group('QuizAttemptStatus', () {
    test('parse maps known values and defaults unknowns to draft', () {
      expect(QuizAttemptStatus.tryParse('draft'), QuizAttemptStatus.draft);
      expect(
        QuizAttemptStatus.tryParse('submitted'),
        QuizAttemptStatus.submitted,
      );
      expect(QuizAttemptStatus.tryParse('other'), isNull);
      expect(QuizAttemptStatus.parse('draft'), QuizAttemptStatus.draft);
      expect(QuizAttemptStatus.parse('submitted'), QuizAttemptStatus.submitted);
      expect(QuizAttemptStatus.parse('other'), QuizAttemptStatus.draft);
    });
  });

  group('collection utils', () {
    test('compare lists, sets, and maps by value', () {
      expect(listEqualsByValue(<int>[1, 2], <int>[1, 2]), isTrue);
      expect(listEqualsByValue(<int>[1, 2], <int>[2, 1]), isFalse);
      expect(setEqualsByValue(<String>{'a', 'b'}, <String>{'b', 'a'}), isTrue);
      expect(
        mapEqualsByValue(<String, dynamic>{'k': 1}, <String, dynamic>{'k': 1}),
        isTrue,
      );
      expect(
        mapEqualsByValue(<String, dynamic>{'k': 1}, <String, dynamic>{'k': 2}),
        isFalse,
      );
    });
  });
}

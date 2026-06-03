import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('QuizValidator', () {
    const QuizValidator validator = QuizValidator();

    test('returns issue when quiz has no questions', () {
      final Quiz quiz = Quiz(
        title: 'Empty Quiz',
        questions: <Question>[],
      );

      final List<QuizValidationIssue> issues = validator.validate(quiz);

      expect(issues, isNotEmpty);
      expect(issues.first.code, 'quiz.questions.empty');
    });

    test('returns issue for duplicate question ids', () {
      final Quiz quiz = Quiz(
        questions: <Question>[
          Question(
            id: 'q1',
            type: QuestionType.singleChoice,
            text: 'Question 1',
            options: <OptionItem>[
              const OptionItem(id: 'a', text: 'A'),
              const OptionItem(id: 'b', text: 'B'),
            ],
            correctOptionIds: <String>{'a'},
          ),
          Question(
            id: 'q1',
            type: QuestionType.singleChoice,
            text: 'Question 2',
            options: <OptionItem>[
              const OptionItem(id: 'a', text: 'A'),
              const OptionItem(id: 'b', text: 'B'),
            ],
            correctOptionIds: <String>{'b'},
          ),
        ],
      );

      final List<QuizValidationIssue> issues = validator.validate(quiz);

      expect(
        issues.any(
          (QuizValidationIssue issue) => issue.code == 'question.id.duplicate',
        ),
        isTrue,
      );
    });

    test('returns issue for invalid single choice answer count', () {
      final Quiz quiz = Quiz(
        questions: <Question>[
          Question(
            id: 'q1',
            type: QuestionType.singleChoice,
            text: 'Pick one',
            options: <OptionItem>[
              const OptionItem(id: 'a', text: 'A'),
              const OptionItem(id: 'b', text: 'B'),
            ],
            correctOptionIds: <String>{'a', 'b'},
          ),
        ],
      );

      final List<QuizValidationIssue> issues = validator.validate(quiz);

      expect(
        issues.any(
          (QuizValidationIssue issue) =>
              issue.code == 'question.single_choice.invalid_correct_count',
        ),
        isTrue,
      );
    });

    test('returns issue for duplicate option ids', () {
      final Quiz quiz = Quiz(
        questions: <Question>[
          Question(
            id: 'q1',
            type: QuestionType.multipleChoice,
            text: 'Pick many',
            options: <OptionItem>[
              const OptionItem(id: 'a', text: 'Option A'),
              const OptionItem(id: 'a', text: 'Option B'),
            ],
            correctOptionIds: <String>{'a'},
          ),
        ],
      );

      final List<QuizValidationIssue> issues = validator.validate(quiz);

      expect(
        issues.any(
          (QuizValidationIssue issue) => issue.code == 'option.id.duplicate',
        ),
        isTrue,
      );
    });

    test('throws QuizFormatException for invalid quiz', () {
      final Quiz quiz = Quiz(
        questions: <Question>[
          Question(
            id: '',
            type: QuestionType.singleChoice,
            text: '',
            options: <OptionItem>[
              const OptionItem(id: '', text: ''),
            ],
            correctOptionIds: <String>{'missing'},
          ),
        ],
      );

      expect(
        () => validator.validateOrThrow(quiz),
        throwsA(isA<QuizFormatException>()),
      );
    });

    test('passes valid quiz without issues', () {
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
          Question(
            id: 'q2',
            type: QuestionType.multipleChoice,
            text: 'Select prime numbers',
            options: <OptionItem>[
              const OptionItem(id: 'a', text: '2'),
              const OptionItem(id: 'b', text: '3'),
              const OptionItem(id: 'c', text: '4'),
            ],
            correctOptionIds: <String>{'a', 'b'},
          ),
        ],
      );

      final List<QuizValidationIssue> issues = validator.validate(quiz);
      expect(issues, isEmpty);
    });
  });
}

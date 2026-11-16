import 'package:mcq_engine/mcq_engine.dart';
import 'package:test/test.dart';

void main() {
  group('performance smoke', () {
    test('randomize and evaluate 1000 questions within budget', () {
      final List<Question> questions = List<Question>.generate(1000, (
        int index,
      ) {
        final String id = 'q$index';
        return Question(
          id: id,
          type: index.isEven
              ? QuestionType.singleChoice
              : QuestionType.multipleChoice,
          text: 'Question $index',
          options: <OptionItem>[
            OptionItem(id: 'a', text: 'A$id'),
            OptionItem(id: 'b', text: 'B$id'),
            OptionItem(id: 'c', text: 'C$id'),
            OptionItem(id: 'd', text: 'D$id'),
          ],
          correctOptionIds: index.isEven ? <String>{'b'} : <String>{'a', 'c'},
          points: index.isEven ? 1 : 2,
        );
      });

      final Quiz quiz = Quiz(
        id: 'perf_quiz',
        title: 'Performance Quiz',
        passingPercentage: 50,
        questions: questions,
      );

      final List<UserAnswer> answers = questions
          .map(
            (Question question) => UserAnswer(
              questionId: question.id,
              selectedOptionIds: Set<String>.from(question.correctOptionIds),
            ),
          )
          .toList();

      final Stopwatch stopwatch = Stopwatch()..start();

      final Quiz randomized = const QuizRandomizer().randomize(
        quiz: quiz,
        config: const QuizConfig(
          shuffleQuestions: true,
          shuffleOptions: true,
          seed: 42,
        ),
      );

      final EvaluationResult result = const QuizEvaluator().evaluate(
        quiz: randomized,
        answers: answers,
      );

      stopwatch.stop();

      expect(randomized.questions.length, 1000);
      expect(result.correctCount, 1000);
      expect(result.passed, isTrue);
      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(2000),
        reason:
            'Expected randomize+evaluate of 1000 questions under 2s, '
            'took ${stopwatch.elapsedMilliseconds}ms',
      );
    });
  });
}

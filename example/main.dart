// ignore_for_file: avoid_print

import 'dart:io';

import 'package:mcq_engine/mcq_engine.dart';

Future<void> main() async {
  final Directory dataDir = Directory(
    '${File(Platform.script.toFilePath()).parent.path}/data',
  );

  final String jsonSource = await File(
    '${dataDir.path}/basic_math.json',
  ).readAsString();
  final String markdownSource = await File(
    '${dataDir.path}/basic_math.md',
  ).readAsString();

  final Quiz jsonQuiz = const JsonQuizParser().parseString(jsonSource);
  final Quiz markdownQuiz = const MarkdownQuizParser().parse(markdownSource);

  print('Parsed JSON quiz: ${jsonQuiz.title} (${jsonQuiz.questions.length} q)');
  print(
    'Parsed Markdown quiz: ${markdownQuiz.title} '
    '(${markdownQuiz.questions.length} q)',
  );

  final Quiz randomized = const QuizRandomizer().randomize(
    quiz: jsonQuiz,
    config: const QuizConfig(
      shuffleQuestions: true,
      shuffleOptions: true,
      seed: 42,
    ),
  );

  final List<UserAnswer> answers = <UserAnswer>[
    UserAnswer(questionId: 'q1', selectedOptionIds: <String>{'b'}),
    UserAnswer(questionId: 'q2', selectedOptionIds: <String>{'b', 'c'}),
    UserAnswer(questionId: 'q3', selectedOptionIds: <String>{'t'}),
    UserAnswer(
      questionId: 'q4',
      matchedOptionIds: <String, String>{'add': 'four', 'mul': 'six'},
    ),
  ];

  final EvaluationResult result = const QuizEvaluator().evaluate(
    quiz: randomized,
    answers: answers,
  );

  print(
    'Score: ${result.totalScore}/${result.maxScore} '
    '(${result.percentage.toStringAsFixed(0)}%) '
    'passed=${result.passed}',
  );

  final QuizAttempt attempt = QuizAttempt(
    id: 'attempt_demo',
    quizId: jsonQuiz.id ?? 'quiz_math_basic',
    answers: answers,
    startedAt: DateTime.now().toUtc(),
    submittedAt: DateTime.now().toUtc(),
    status: QuizAttemptStatus.submitted,
  );

  final QuizAttemptSummary summary = const AttemptSerializer().buildSummary(
    attempt: attempt,
    evaluationResult: result,
  );

  print(
    'Attempt summary: ${summary.correctCount}/${summary.totalQuestions} '
    'correct',
  );
}

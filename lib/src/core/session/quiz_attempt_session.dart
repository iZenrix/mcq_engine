import '../../evaluation/evaluation_result.dart';
import '../../evaluation/quiz_evaluator.dart';
import '../../utils/attempt_serializer.dart';
import '../../utils/quiz_randomizer.dart';
import '../enums/scoring_mode.dart';
import '../models/quiz.dart';
import '../models/quiz_attempt.dart';
import '../models/quiz_attempt_summary.dart';
import '../models/quiz_config.dart';
import '../models/user_answer.dart';

/// Mutable helper for a start → answer → finish attempt workflow.
class QuizAttemptSession {
  QuizAttemptSession._({
    required this.quiz,
    required QuizAttempt attempt,
    required this.config,
    required this.evaluator,
    required this.scoringMode,
  }) : _attempt = attempt,
       _answersByQuestionId = <String, UserAnswer>{
         for (final UserAnswer answer in attempt.answers)
           answer.questionId: answer,
       };

  /// Starts a new draft attempt for [quiz].
  factory QuizAttemptSession.start({
    required Quiz quiz,
    required String attemptId,
    QuizConfig config = const QuizConfig(),
    QuizEvaluator evaluator = const QuizEvaluator(),
    QuizRandomizer randomizer = const QuizRandomizer(),
    ScoringMode scoringMode = ScoringMode.exactMatch,
    DateTime? startedAt,
  }) {
    final Quiz preparedQuiz = randomizer.randomize(quiz: quiz, config: config);

    return QuizAttemptSession._(
      quiz: preparedQuiz,
      attempt: QuizAttempt(
        id: attemptId,
        quizId: preparedQuiz.id ?? '',
        answers: const <UserAnswer>[],
        startedAt: startedAt ?? DateTime.now().toUtc(),
      ),
      config: config,
      evaluator: evaluator,
      scoringMode: scoringMode,
    );
  }

  /// Quiz used by this session (possibly shuffled).
  final Quiz quiz;

  /// Runtime config captured when the session started.
  final QuizConfig config;

  /// Evaluator used by [finish].
  final QuizEvaluator evaluator;

  /// Default scoring mode for [finish].
  final ScoringMode scoringMode;

  QuizAttempt _attempt;
  final Map<String, UserAnswer> _answersByQuestionId;
  EvaluationResult? _result;
  QuizAttemptSummary? _summary;

  /// Current attempt snapshot.
  QuizAttempt get attempt => _attempt;

  /// Whether the attempt has already been submitted.
  bool get isFinished => _attempt.isSubmitted;

  /// Latest evaluation result after [finish], if any.
  EvaluationResult? get result => _result;

  /// Latest summary after [finish], if any.
  QuizAttemptSummary? get summary => _summary;

  /// Records or replaces an answer for a question.
  void answer(UserAnswer userAnswer) {
    _ensureOpen();
    _answersByQuestionId[userAnswer.questionId] = userAnswer;
    _attempt = _attempt.copyWith(answers: _answersByQuestionId.values.toList());
  }

  /// Convenience wrapper around [answer] for choice questions.
  void answerQuestion(String questionId, Set<String> selectedOptionIds) {
    answer(
      UserAnswer(questionId: questionId, selectedOptionIds: selectedOptionIds),
    );
  }

  /// Convenience wrapper around [answer] for matching questions.
  void answerMatches(String questionId, Map<String, String> matchedOptionIds) {
    answer(
      UserAnswer(questionId: questionId, matchedOptionIds: matchedOptionIds),
    );
  }

  /// Submits the attempt, evaluates answers, and builds a summary.
  EvaluationResult finish({
    ScoringMode? scoringMode,
    double? passingPercentage,
    DateTime? submittedAt,
  }) {
    _ensureOpen();

    final DateTime finishedAt = submittedAt ?? DateTime.now().toUtc();
    _attempt = _attempt.copyWith(
      answers: _answersByQuestionId.values.toList(),
      submittedAt: finishedAt,
      status: QuizAttemptStatus.submitted,
    );

    final EvaluationResult evaluation = evaluator.evaluate(
      quiz: quiz,
      answers: _attempt.answers,
      scoringMode: scoringMode ?? this.scoringMode,
      passingPercentage:
          passingPercentage ??
          config.passingPercentage ??
          quiz.passingPercentage,
    );

    _result = evaluation;
    _summary = const AttemptSerializer().buildSummary(
      attempt: _attempt,
      evaluationResult: evaluation,
    );

    return evaluation;
  }

  void _ensureOpen() {
    if (isFinished) {
      throw StateError('Quiz attempt session is already finished.');
    }
  }
}

import 'package:flutter/material.dart';
import 'package:mcq_engine/mcq_engine.dart';
import 'package:mcq_engine_example/theme.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.quiz,
    required this.result,
    required this.summary,
  });

  final Quiz quiz;
  final EvaluationResult result;
  final QuizAttemptSummary summary;

  @override
  Widget build(BuildContext context) {
    final bool passed = result.passed ?? result.percentage >= 70;
    final Color statusColor =
        passed ? ExampleTheme.success : ExampleTheme.danger;

    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: <Widget>[
            Text(
              passed ? 'Passed' : 'Not passed',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${result.totalScore.toStringAsFixed(result.totalScore % 1 == 0 ? 0 : 1)}'
              ' / ${result.maxScore.toStringAsFixed(result.maxScore % 1 == 0 ? 0 : 1)}'
              '  ·  ${result.percentage.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${summary.correctCount} correct · '
              '${summary.wrongCount} wrong · '
              '${summary.unansweredCount} unanswered',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: ExampleTheme.ink.withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 24),
            ...result.questionResults.map((QuestionResult item) {
              final Question question = quiz.questions.firstWhere(
                (Question q) => q.id == item.questionId,
              );
              return _ResultTile(question: question, item: item);
            }),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
              },
              child: const Text('Back to home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.question, required this.item});

  final Question question;
  final QuestionResult item;

  @override
  Widget build(BuildContext context) {
    final Color tone =
        item.isCorrect ? ExampleTheme.success : ExampleTheme.danger;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD6D0C4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    item.isCorrect ? Icons.check_circle : Icons.cancel,
                    color: tone,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      question.text,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${item.score}/${item.maxScore}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: tone,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Selected: ${_formatSelected(question, item)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (question.explanation != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  question.explanation!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ExampleTheme.ink.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatSelected(Question question, QuestionResult item) {
    if (!item.isAnswered) {
      return '—';
    }
    if (question.type == QuestionType.matching) {
      return item.selectedOptionIds.join(', ');
    }

    final Map<String, String> labels = <String, String>{
      for (final OptionItem option in question.options) option.id: option.text,
    };
    return item.selectedOptionIds
        .map((String id) => labels[id] ?? id)
        .join(', ');
  }
}

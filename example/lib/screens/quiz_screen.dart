import 'package:flutter/material.dart';
import 'package:mcq_engine/mcq_engine.dart';
import 'package:mcq_engine_example/screens/result_screen.dart';
import 'package:mcq_engine_example/theme.dart';
import 'package:mcq_engine_example/widgets/question_view.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.session});

  final QuizAttemptSession session;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<Question> _questions = widget.session.quiz.questions;
  int _index = 0;

  final Map<String, Set<String>> _choiceDrafts = <String, Set<String>>{};
  final Map<String, Map<String, String>> _matchDrafts =
      <String, Map<String, String>>{};

  Question get _current => _questions[_index];

  bool get _isLast => _index >= _questions.length - 1;

  void _persistCurrentDraft() {
    final Question question = _current;
    if (question.type == QuestionType.matching) {
      final Map<String, String> matches =
          _matchDrafts[question.id] ?? <String, String>{};
      if (matches.isNotEmpty) {
        widget.session.answerMatches(question.id, Map<String, String>.from(matches));
      }
      return;
    }

    final Set<String> selected = _choiceDrafts[question.id] ?? <String>{};
    if (selected.isNotEmpty) {
      widget.session.answerQuestion(question.id, Set<String>.from(selected));
    }
  }

  void _goNext() {
    _persistCurrentDraft();
    if (_isLast) {
      final EvaluationResult result = widget.session.finish();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => ResultScreen(
            quiz: widget.session.quiz,
            result: result,
            summary: widget.session.summary!,
          ),
        ),
      );
      return;
    }

    setState(() => _index += 1);
  }

  void _goBack() {
    if (_index == 0) {
      return;
    }
    _persistCurrentDraft();
    setState(() => _index -= 1);
  }

  @override
  Widget build(BuildContext context) {
    final Question question = _current;
    final double progress = (_index + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.session.quiz.title ?? 'Quiz'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFD6D0C4),
            color: ExampleTheme.accent,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: <Widget>[
                  Text(
                    'Question ${_index + 1} of ${_questions.length}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const Spacer(),
                  _TypeBadge(type: question.type),
                ],
              ),
            ),
            Expanded(
              child: QuestionView(
                question: question,
                selectedOptionIds:
                    _choiceDrafts[question.id] ?? const <String>{},
                matchedOptionIds:
                    _matchDrafts[question.id] ?? const <String, String>{},
                onChoiceChanged: (Set<String> selected) {
                  setState(() => _choiceDrafts[question.id] = selected);
                },
                onMatchChanged: (Map<String, String> matches) {
                  setState(() => _matchDrafts[question.id] = matches);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _index == 0 ? null : _goBack,
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _goNext,
                      child: Text(_isLast ? 'Finish' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final QuestionType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ExampleTheme.accentSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        type.wireName,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: ExampleTheme.accent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

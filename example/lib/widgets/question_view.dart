import 'package:flutter/material.dart';
import 'package:mcq_engine/mcq_engine.dart';
import 'package:mcq_engine_example/theme.dart';

class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.question,
    required this.selectedOptionIds,
    required this.matchedOptionIds,
    required this.onChoiceChanged,
    required this.onMatchChanged,
  });

  final Question question;
  final Set<String> selectedOptionIds;
  final Map<String, String> matchedOptionIds;
  final ValueChanged<Set<String>> onChoiceChanged;
  final ValueChanged<Map<String, String>> onMatchChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      children: <Widget>[
        Text(
          question.text,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        if (question.points != 1) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            '${question.points} points',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: ExampleTheme.accent,
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (question.type == QuestionType.matching)
          _MatchingEditor(
            question: question,
            matchedOptionIds: matchedOptionIds,
            onChanged: onMatchChanged,
          )
        else
          _ChoiceEditor(
            question: question,
            selectedOptionIds: selectedOptionIds,
            onChanged: onChoiceChanged,
          ),
      ],
    );
  }
}

class _ChoiceEditor extends StatelessWidget {
  const _ChoiceEditor({
    required this.question,
    required this.selectedOptionIds,
    required this.onChanged,
  });

  final Question question;
  final Set<String> selectedOptionIds;
  final ValueChanged<Set<String>> onChanged;

  bool get _multi => question.type == QuestionType.multipleChoice;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: question.options.map((OptionItem option) {
        final bool selected = selectedOptionIds.contains(option.id);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: selected ? ExampleTheme.accentSoft : Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                final Set<String> next = Set<String>.from(selectedOptionIds);
                if (_multi) {
                  if (selected) {
                    next.remove(option.id);
                  } else {
                    next.add(option.id);
                  }
                } else {
                  next
                    ..clear()
                    ..add(option.id);
                }
                onChanged(next);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? ExampleTheme.accent
                        : const Color(0xFFD6D0C4),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      _multi
                          ? (selected
                                ? Icons.check_box
                                : Icons.check_box_outline_blank)
                          : (selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off),
                      color: selected
                          ? ExampleTheme.accent
                          : ExampleTheme.ink.withValues(alpha: 0.45),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        option.text,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MatchingEditor extends StatelessWidget {
  const _MatchingEditor({
    required this.question,
    required this.matchedOptionIds,
    required this.onChanged,
  });

  final Question question;
  final Map<String, String> matchedOptionIds;
  final ValueChanged<Map<String, String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: question.options.map((OptionItem prompt) {
        final String? selectedTarget = matchedOptionIds[prompt.id];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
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
                  Text(
                    prompt.text,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey<String>(
                      '${prompt.id}:${selectedTarget ?? ''}',
                    ),
                    initialValue: selectedTarget,
                    decoration: InputDecoration(
                      labelText: 'Match with',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: question.matchTargets
                        .map(
                          (OptionItem target) => DropdownMenuItem<String>(
                            value: target.id,
                            child: Text(target.text),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }
                      final Map<String, String> next =
                          Map<String, String>.from(matchedOptionIds);
                      next[prompt.id] = value;
                      onChanged(next);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mcq_engine/mcq_engine.dart';
import 'package:mcq_engine_example/quiz_loader.dart';
import 'package:mcq_engine_example/screens/quiz_screen.dart';
import 'package:mcq_engine_example/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const QuizLoader _loader = QuizLoader();

  bool _useMarkdown = false;
  bool _shuffle = true;
  ScoringMode _scoringMode = ScoringMode.exactMatch;
  bool _loading = false;
  String? _error;

  Future<void> _startQuiz() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final Quiz source = _useMarkdown
          ? await _loader.loadMarkdownFixture()
          : await _loader.loadJsonFixture();

      final QuizAttemptSession session = QuizAttemptSession.start(
        quiz: source,
        attemptId: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        config: QuizConfig(
          shuffleQuestions: _shuffle,
          shuffleOptions: _shuffle,
          seed: 42,
          passingPercentage: source.passingPercentage,
        ),
        scoringMode: _scoringMode,
      );

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => QuizScreen(session: session),
        ),
      );
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: <Widget>[
            Text(
              'mcq_engine',
              style: textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: ExampleTheme.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Interactive demo of parse → session → evaluate '
              'for single choice, multiple choice, true/false, and matching.',
              style: textTheme.bodyLarge?.copyWith(
                color: ExampleTheme.ink.withValues(alpha: 0.72),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),
            _SettingsCard(
              useMarkdown: _useMarkdown,
              shuffle: _shuffle,
              scoringMode: _scoringMode,
              onUseMarkdownChanged: (bool value) {
                setState(() => _useMarkdown = value);
              },
              onShuffleChanged: (bool value) {
                setState(() => _shuffle = value);
              },
              onScoringModeChanged: (ScoringMode value) {
                setState(() => _scoringMode = value);
              },
            ),
            const SizedBox(height: 24),
            if (_error != null) ...<Widget>[
              Text(
                _error!,
                style: textTheme.bodyMedium?.copyWith(
                  color: ExampleTheme.danger,
                ),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: _loading ? null : _startQuiz,
              child: Text(_loading ? 'Loading…' : 'Start quiz'),
            ),
            const SizedBox(height: 12),
            Text(
              'The package itself is headless. This Flutter UI is only an '
              'example consumer.',
              style: textTheme.bodySmall?.copyWith(
                color: ExampleTheme.ink.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.useMarkdown,
    required this.shuffle,
    required this.scoringMode,
    required this.onUseMarkdownChanged,
    required this.onShuffleChanged,
    required this.onScoringModeChanged,
  });

  final bool useMarkdown;
  final bool shuffle;
  final ScoringMode scoringMode;
  final ValueChanged<bool> onUseMarkdownChanged;
  final ValueChanged<bool> onShuffleChanged;
  final ValueChanged<ScoringMode> onScoringModeChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD6D0C4)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: <Widget>[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Load Markdown fixture'),
              subtitle: Text(useMarkdown ? 'basic_math.md' : 'basic_math.json'),
              value: useMarkdown,
              onChanged: onUseMarkdownChanged,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Shuffle questions & options'),
              subtitle: const Text('Deterministic seed: 42'),
              value: shuffle,
              onChanged: onShuffleChanged,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Scoring mode',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ScoringMode.values.map((ScoringMode mode) {
                final bool selected = mode == scoringMode;
                return ChoiceChip(
                  label: Text(_labelFor(mode)),
                  selected: selected,
                  onSelected: (_) => onScoringModeChanged(mode),
                  selectedColor: ExampleTheme.accent,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : ExampleTheme.ink,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  String _labelFor(ScoringMode mode) {
    return switch (mode) {
      ScoringMode.exactMatch => 'Exact',
      ScoringMode.partialCredit => 'Partial',
      ScoringMode.negativeMarking => 'Negative',
    };
  }
}

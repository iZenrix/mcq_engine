import 'dart:io';

/// Prints line coverage from [coverage/lcov.info] and exits non-zero when
/// below the requested minimum percentage.
void main(List<String> args) {
  var minPercent = 50.0;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--min' && i + 1 < args.length) {
      minPercent = double.parse(args[i + 1]);
    }
  }

  final File lcovFile = File('coverage/lcov.info');
  if (!lcovFile.existsSync()) {
    stderr.writeln('Missing coverage/lcov.info. Run coverage first.');
    exitCode = 1;
    return;
  }

  var hit = 0;
  var found = 0;
  for (final String line in lcovFile.readAsLinesSync()) {
    if (line.startsWith('LH:')) {
      hit += int.parse(line.substring(3));
    } else if (line.startsWith('LF:')) {
      found += int.parse(line.substring(3));
    }
  }

  if (found == 0) {
    stderr.writeln('No line coverage data found in coverage/lcov.info.');
    exitCode = 1;
    return;
  }

  final double percent = hit * 100 / found;
  stdout.writeln(
    'Line coverage: ${percent.toStringAsFixed(1)}% '
    '($hit/$found). Minimum: ${minPercent.toStringAsFixed(1)}%.',
  );

  if (percent + 0.05 < minPercent) {
    stderr.writeln('Coverage is below the required minimum.');
    exitCode = 1;
  }
}

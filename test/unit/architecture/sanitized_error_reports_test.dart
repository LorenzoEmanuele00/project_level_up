import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// An error can quote the values being saved (names, notes), and a log does not
/// ask for consent: no report carries them, nor the id of a habit or reward.
/// Each part of a report is checked against what it may be.
///
/// The only values that may be interpolated: fixed verbs written in the code.
const _fixedWords = {'what', 'doing'};

/// The text of every `FlutterErrorDetails(...)` in `lib`, by place.
Map<String, String> _reports() {
  final opening = RegExp(r'\bFlutterErrorDetails\(');
  final reports = <String, String>{};
  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));

  for (final file in sources) {
    final text = file.readAsStringSync();
    for (final match in opening.allMatches(text)) {
      var depth = 1;
      var end = match.end;
      while (end < text.length && depth > 0) {
        if (text[end] == '(') depth++;
        if (text[end] == ')') depth--;
        end++;
      }
      final line = '\n'.allMatches(text.substring(0, match.start)).length + 1;
      reports['${file.path}:$line'] = text.substring(match.end, end - 1);
    }
  }
  return reports;
}

void main() {
  final reports = _reports();

  List<String> failing(bool Function(String report) isSafe) => [
    for (final MapEntry(:key, :value) in reports.entries)
      if (!isSafe(value)) key,
  ];

  /// Whether every [name] argument of [report] has the shape of [allowed].
  bool only(String report, String name, String allowed) =>
      RegExp('\\b$name\\s*:').allMatches(report).length ==
      RegExp('\\b$name\\s*:\\s*$allowed').allMatches(report).length;

  test('the scan finds the reports', () {
    expect(reports, isNotEmpty);
  });

  test('the exception is sanitized', () {
    expect(
      failing(
        (report) =>
            report.contains('exception') &&
            only(report, 'exception', r'sanitizedError\('),
      ),
      isEmpty,
    );
  });

  test('context and library are plain literals', () {
    expect(
      failing(
        (report) =>
            only(
              report,
              'context',
              r"ErrorDescription\(\s*'[^']*'\s*,?\s*\)",
            ) &&
            // Or the one of the report being rebuilt without its data.
            only(report, 'library', r"('[^'$]*'|details\.library)\s*(,|$)"),
      ),
      isEmpty,
    );
  });

  test('nothing but fixed verbs is interpolated', () {
    final interpolation = RegExp(r'\$\{?(\w+)');

    expect(
      failing(
        (report) => interpolation
            .allMatches(report)
            .every((match) => _fixedWords.contains(match.group(1))),
      ),
      isEmpty,
    );
  });

  test('no further information is collected', () {
    expect(
      failing((report) => !report.contains('informationCollector')),
      isEmpty,
    );
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// An error can quote the values being saved (names, notes), so nothing is
/// logged as it is: every report goes through `sanitizedError`.
void main() {
  test('every error report in lib is sanitized', () {
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    final raw = <String>[];
    var reports = 0;

    // Over the whole text: a report may sit on one line.
    final argument = RegExp(r'\bexception\s*:');
    final sanitized = RegExp(r'\s*sanitizedError\(');

    for (final file in sources) {
      final text = file.readAsStringSync();
      for (final match in argument.allMatches(text)) {
        reports++;
        if (sanitized.matchAsPrefix(text, match.end) == null) {
          final line =
              '\n'.allMatches(text.substring(0, match.start)).length + 1;
          raw.add('${file.path}:$line');
        }
      }
    }

    expect(reports, greaterThan(0), reason: 'the scan found no report');
    expect(raw, isEmpty);
  });
}

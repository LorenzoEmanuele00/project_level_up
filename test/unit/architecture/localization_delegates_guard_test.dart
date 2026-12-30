import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The generated list still holds the delegates of `flutter_localizations`,
/// which do not work with `material_ui` and `cupertino_ui`: the app has its
/// own list in `lib/app/localization_delegates.dart`.
final _generatedList = RegExp(
  r'AppLocalizations\s*\.\s*localizationsDelegates',
);

bool _uses(File file) => file
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n')
    .contains(_generatedList);

void main() {
  test('nothing uses the generated list of localization delegates', () {
    final offenders = [
      for (final root in ['lib', 'test'])
        for (final entity in Directory(root).listSync(recursive: true))
          if (entity is File &&
              entity.path.endsWith('.dart') &&
              !entity.path.startsWith('lib/l10n/') &&
              _uses(entity))
            entity.path,
    ];

    expect(offenders, isEmpty);
  });
}

import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/mission_stats.dart';
import 'package:levelup/state/mission_providers.dart';
import 'package:levelup/ui/screens/mission_stats_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';
import '../../unit/domain/support/mission_fixture.dart';

/// The app font: with the square test font the widths would not be those of
/// a device.
Future<void> _loadAppFont() async {
  final loader = FontLoader('SpaceMono');
  for (final weight in ['Regular', 'Bold']) {
    final bytes = File('assets/fonts/SpaceMono-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadAppFont);

  const titles = {
    'it': [
      'Missione di oggi',
      'Completate questa settimana',
      'EXP questa settimana',
      'Costanza per habit',
    ],
    'en': [
      "Today's mission",
      'Done this week',
      'EXP this week',
      'Consistency by habit',
    ],
  };

  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 1.3, 2.0]) {
      for (final MapEntry(key: language, value: expected) in titles.entries) {
        testWidgets('titles are whole at 320pt, scale $scale, $language, '
            '${brightness.name}', (tester) async {
          tester.view.physicalSize = const Size(320, 2600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                missionStatsProvider.overrideWithValue(
                  AsyncData(
                    summarizeMission(
                      habits: missionHabits,
                      completions: missionCompletions,
                      day: missionToday,
                    ),
                  ),
                ),
              ],
              child: widgetHost(
                MissionStatsSheet(onClose: () {}),
                locale: Locale(language),
                brightness: brightness,
                textScale: scale,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          for (final title in expected) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.text(title),
            );
            expect(paragraph.didExceedMaxLines, isFalse, reason: title);
          }
        });
      }
    }
  }
}

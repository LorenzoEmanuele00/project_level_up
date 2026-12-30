import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:material_ui/material_ui.dart' show Brightness, Color;

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05;
  final y = b.computeLuminance() + .05;
  return math.max(x, y) / math.min(x, y);
}

void main() {
  for (final brightness in Brightness.values) {
    for (final key in AccentKey.values) {
      test('destructive text contrast ${key.name} ${brightness.name}', () {
        final accent = Palettes.accent(key);
        final colors = brightness == Brightness.light
            ? AppColors.light(accent)
            : AppColors.dark(accent);
        final red = colors.hue(HabitHue.red);
        final fill = Color.alphaBlend(red.tint, colors.bg);

        expect(
          _contrast(colors.destructiveInk, fill),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  }
}

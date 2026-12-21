import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/swatch_tile.dart';
import 'package:material_ui/material_ui.dart';

/// A colour of the hue picker: a square filled with the ink of [hue] and its
/// [label] below. Selected, it shows a check and a double ring (surface, then
/// the hue colour).
class HueSwatch extends StatelessWidget {
  const HueSwatch({
    required this.hue,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final HabitHue hue;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SwatchTile(
    color: context.colors.hue(hue).ink,
    label: label,
    selected: selected,
    onTap: onTap,
  );
}

import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/ui/atoms/swatch_tile.dart';
import 'package:material_ui/material_ui.dart';

/// A colour of the accent picker: a square filled with the colour of
/// [accent] (the same whatever accent is current) and its [label] below.
/// Selected, it shows a check and a double ring.
class AccentSwatch extends StatelessWidget {
  const AccentSwatch({
    required this.accent,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AccentKey accent;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SwatchTile(
    color: Palettes.accent(accent),
    label: label,
    selected: selected,
    onTap: onTap,
  );
}

import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:material_ui/material_ui.dart';

const _chevronIcon = 'chevron-down';
const _chevronSize = 16.0;
const _chevronQuarterTurns = 3;
const _trailingGap = Spacing.sm;

/// A row of the settings list: the [label] on the left and, on the right, a
/// switch, a status or a value. Rows are separated by a `line` divider and
/// the whole row is tappable.
///
/// Three kinds: [SettingsRow.toggle] (a switch, with an optional detail under
/// the label), [SettingsRow.status] (a
/// read-only state, green when active) and [SettingsRow.value] (a value, or
/// just a chevron, that opens something; plain information without
/// `onTap`).
class SettingsRow extends StatelessWidget {
  const SettingsRow.toggle({
    required this.label,
    required bool value,
    required ValueChanged<bool> this._onChanged,
    String? detail,
    this.divider = true,
    super.key,
  }) : _kind = _Kind.toggle,
       _toggled = value,
       _text = detail,
       _active = false,
       _onTap = null;

  const SettingsRow.status({
    required this.label,
    required String status,
    this._active = false,
    this.divider = true,
    super.key,
  }) : _kind = _Kind.status,
       _text = status,
       _toggled = false,
       _onChanged = null,
       _onTap = null;

  const SettingsRow.value({
    required this.label,
    String? value,
    this._onTap,
    this.divider = true,
    super.key,
  }) : _kind = _Kind.value,
       _text = value,
       _active = false,
       _toggled = false,
       _onChanged = null;

  final String label;

  /// Whether a divider closes the row; false for the last one of a group.
  final bool divider;

  final _Kind _kind;
  final bool _toggled;
  final ValueChanged<bool>? _onChanged;
  final String? _text;
  final bool _active;
  final VoidCallback? _onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider
              ? Border(bottom: BorderSide(color: colors.line))
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Spacing.sm,
            horizontal: Spacing.lg,
          ),
          child: Row(
            children: [
              Expanded(child: _title(context)),
              _trailing(context),
            ],
          ),
        ),
      ),
    );
    return switch (_kind) {
      _Kind.toggle => _toggleRow(row),
      _Kind.status => MergeSemantics(child: row),
      _Kind.value =>
        _onTap == null
            ? MergeSemantics(child: row)
            : Pressable(onTap: _onTap, child: row),
    };
  }

  /// The text under the label of a switch row.
  String? get _detail => _kind == _Kind.toggle ? _text : null;

  Widget _title(BuildContext context) {
    final colors = context.colors;
    final title = Text(
      label,
      style: AppText.body.copyWith(color: colors.onCanvas),
    );
    final detail = _detail;
    if (detail == null) return title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        Text(detail, style: AppText.caption.copyWith(color: colors.text2)),
      ],
    );
  }

  Widget _toggleRow(Widget row) {
    final onChanged = _onChanged!;
    void flip() => onChanged(!_toggled);
    return Semantics(
      container: true,
      focusable: true,
      enabled: true,
      toggled: _toggled,
      label: [label, ?_detail].join(', '),
      onTap: flip,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: flip,
          child: row,
        ),
      ),
    );
  }

  Widget _trailing(BuildContext context) {
    final colors = context.colors;
    final text = _text;
    return switch (_kind) {
      _Kind.toggle => Switch(
        value: _toggled,
        onChanged: _onChanged,
        activeTrackColor: colors.accent,
        activeThumbColor: colors.onAccent,
      ),
      _Kind.status => Text(
        text ?? '',
        style: AppText.caption.copyWith(
          color: _active ? colors.hue(HabitHue.green).ink : colors.text3,
        ),
      ),
      _Kind.value => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (text != null)
            Text(text, style: AppText.caption.copyWith(color: colors.text2)),
          if (_onTap != null) ...[
            if (text != null) const SizedBox(width: _trailingGap),
            ExcludeSemantics(
              child: RotatedBox(
                quarterTurns: _chevronQuarterTurns,
                child: AppIcon(
                  _chevronIcon,
                  size: _chevronSize,
                  color: colors.text3,
                ),
              ),
            ),
          ],
        ],
      ),
    };
  }
}

enum _Kind { toggle, status, value }

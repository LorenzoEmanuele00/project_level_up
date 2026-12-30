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
  SettingsRow.toggle({
    required this.label,
    required bool value,
    required ValueChanged<bool> onChanged,
    String? detail,
    this.divider = true,
    super.key,
  }) : _content = _Toggle(value, onChanged, detail);

  SettingsRow.status({
    required this.label,
    required String status,
    bool active = false,
    this.divider = true,
    super.key,
  }) : _content = _Status(status, active);

  SettingsRow.value({
    required this.label,
    String? value,
    VoidCallback? onTap,
    this.divider = true,
    super.key,
  }) : _content = _Value(value, onTap);

  final String label;

  /// Whether a divider closes the row; false for the last one of a group.
  final bool divider;

  final _Content _content;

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
    return switch (_content) {
      final _Toggle toggle => _toggleRow(row, toggle),
      _Status() => MergeSemantics(child: row),
      _Value(:final onTap) =>
        onTap == null
            ? MergeSemantics(child: row)
            : Pressable(onTap: onTap, child: row),
    };
  }

  /// The text under the label of a switch row.
  String? get _detail => switch (_content) {
    _Toggle(:final detail) => detail,
    _Status() || _Value() => null,
  };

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

  Widget _toggleRow(Widget row, _Toggle toggle) {
    void flip() => toggle.onChanged(!toggle.value);
    return Semantics(
      container: true,
      focusable: true,
      enabled: true,
      toggled: toggle.value,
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
    return switch (_content) {
      _Toggle(:final value, :final onChanged) => Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: colors.accent,
        activeThumbColor: colors.onAccent,
      ),
      _Status(:final status, :final active) => Text(
        status,
        style: AppText.caption.copyWith(
          color: active ? colors.hue(HabitHue.green).ink : colors.text3,
        ),
      ),
      _Value(:final value, :final onTap) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(value, style: AppText.caption.copyWith(color: colors.text2)),
          if (onTap != null) ...[
            if (value != null) const SizedBox(width: _trailingGap),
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

/// What a row holds on its right, and what a tap on it does.
sealed class _Content {}

class _Toggle extends _Content {
  _Toggle(this.value, this.onChanged, this.detail);

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? detail;
}

class _Status extends _Content {
  _Status(this.status, this.active);

  final String status;
  final bool active;
}

class _Value extends _Content {
  _Value(this.value, this.onTap);

  final String? value;
  final VoidCallback? onTap;
}

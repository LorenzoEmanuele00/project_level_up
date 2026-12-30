import 'package:flutter/services.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

const _fieldHeight = 52.0;
const _largeFieldHeight = 56.0;
const _haloWidth = 3.0;

/// Beyond this the placeholder of the large field no longer fits a phone.
const _maxLargeTextScale = 1.5;

/// Cuts the text to [maxRunes] characters, counting a character outside the
/// BMP (an emoji) as one, like `cleanHabitName` does when the habit is saved.
class RuneLimitingFormatter extends TextInputFormatter {
  const RuneLimitingFormatter(this.maxRunes);

  final int maxRunes;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.runes.length <= maxRunes) return newValue;
    final text = String.fromCharCodes(newValue.text.runes.take(maxRunes));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Single-line text field with its [label] above. With the focus it takes an
/// accent border and a soft halo. The text is cut to [maxLength] characters.
///
/// The [large] variant is taller and centres the text; its [label] is only
/// read by screen readers, the screen title already asks the question.
class FormTextField extends StatefulWidget {
  const FormTextField({
    required this.label,
    required this.controller,
    required this.maxLength,
    this.hint,
    this.onChanged,
    this.large = false,
    this.enabled = true,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final int maxLength;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final bool large;

  /// False while the form is saving: the text stays as it was sent.
  final bool enabled;

  @override
  State<FormTextField> createState() => _FormTextFieldState();
}

class _FormTextFieldState extends State<FormTextField> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final focused = _focusNode.hasFocus;
    final hint = widget.hint;
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.large) ...[
          Text(widget.label, style: AppText.tag.copyWith(color: colors.text2)),
          const SizedBox(height: Spacing.sm),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.field),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: colors.accentSoft,
                      spreadRadius: _haloWidth,
                    ),
                  ]
                : const [],
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: widget.large ? _largeFieldHeight : _fieldHeight,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.field),
                border: Border.all(
                  color: focused ? colors.accent : colors.line,
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.lg,
                    vertical: Spacing.sm,
                  ),
                  child: Semantics(
                    label: widget.label,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      readOnly: !widget.enabled,
                      onChanged: widget.onChanged,
                      maxLines: 1,
                      textAlign: widget.large
                          ? TextAlign.center
                          : TextAlign.start,
                      textCapitalization: widget.large
                          ? TextCapitalization.words
                          : TextCapitalization.none,
                      inputFormatters: [
                        RuneLimitingFormatter(widget.maxLength),
                      ],
                      cursorColor: colors.accent,
                      style: AppText.emphasis.copyWith(color: colors.text),
                      decoration: InputDecoration.collapsed(
                        hintText: hint,
                        hintStyle: AppText.emphasis.copyWith(
                          color: colors.text3,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    if (!widget.large) return field;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxLargeTextScale,
      child: field,
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/habit_name.dart';
import 'package:levelup/state/habit_form.dart';
import 'package:levelup/state/habit_providers.dart';
import 'package:levelup/theme/icons.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/form_text_field.dart';
import 'package:levelup/ui/atoms/hue_swatch.dart';
import 'package:levelup/ui/atoms/icon_cell.dart';
import 'package:levelup/ui/atoms/option_chip.dart';
import 'package:levelup/ui/l10n/habit_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/difficulty_option.dart';
import 'package:levelup/ui/molecules/form_section.dart';
import 'package:levelup/ui/molecules/info_note.dart';
import 'package:levelup/ui/organisms/confirm_dialog.dart';
import 'package:levelup/ui/organisms/form_header.dart';
import 'package:levelup/ui/organisms/form_message.dart';

/// Form that creates a habit ([habitId] null) or edits the habit [habitId]:
/// name, colour, icon, difficulty and frequency. Cancel (or the system back)
/// asks before leaving when something changed. [onClose] leaves the form.
///
/// An unknown id, or a habit that does not load, shows a message with a
/// button to close instead of the form.
class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({required this.onClose, this.habitId, super.key});

  final String? habitId;
  final VoidCallback onClose;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  /// Set once the habit loaded: from then on the form stays up, and what was
  /// typed in it, even while the habit reloads. A habit that is gone makes
  /// saving fail, which is told to the user.
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final id = widget.habitId;
    final onClose = widget.onClose;
    if (id == null || _opened) return _FormBody(habitId: id, onClose: onClose);
    final l10n = context.l10n;
    return ref
        .watch(habitProvider(id))
        .when(
          data: (habit) {
            if (habit == null) {
              return FormMessage(
                text: l10n.habitFormNotFound,
                onClose: onClose,
              );
            }
            _opened = true;
            return _FormBody(habitId: id, onClose: onClose);
          },
          error: (_, _) =>
              FormMessage(text: l10n.habitFormLoadError, onClose: onClose),
          loading: () => Scaffold(backgroundColor: context.colors.bg),
        );
  }
}

class _FormBody extends ConsumerStatefulWidget {
  const _FormBody({required this.onClose, this.habitId});

  final String? habitId;
  final VoidCallback onClose;

  @override
  ConsumerState<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends ConsumerState<_FormBody> {
  late final TextEditingController _name;

  late final _provider = habitFormControllerProvider(widget.habitId);

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: ref.read(_provider).draft.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _requestClose() async {
    final state = ref.read(_provider);
    if (state.saving) return;
    if (!state.hasChanges) {
      widget.onClose();
      return;
    }
    final l10n = context.l10n;
    final discard = await showConfirmDialog(
      context,
      title: l10n.formDiscardTitle,
      body: l10n.formDiscardBody,
      keepLabel: l10n.formDiscardKeep,
      confirmLabel: l10n.formDiscardConfirm,
    );
    if (discard && mounted) widget.onClose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final saved = await ref
        .read(_provider.notifier)
        .save(fallbackName: context.l10n.habitFormTitleNew);
    if (saved && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    final form = ref.read(_provider.notifier);
    final l10n = context.l10n;
    return PopScope(
      canPop: !state.hasChanges && !state.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
      },
      child: Scaffold(
        backgroundColor: context.colors.bg,
        body: SafeArea(
          child: Column(
            children: [
              FormHeader(
                cancelLabel: l10n.habitFormCancel,
                title: state.isEditing
                    ? l10n.habitFormTitleEdit
                    : l10n.habitFormTitleNew,
                saveLabel: l10n.habitFormSave,
                onCancel: _requestClose,
                onSave: state.saving ? null : _save,
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    Spacing.sm,
                    Spacing.lg,
                    Spacing.x3,
                  ),
                  child: IgnorePointer(
                    ignoring: state.saving,
                    child: _Fields(
                      state: state,
                      form: form,
                      nameController: _name,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The fields of the form, from the name to the notes.
class _Fields extends StatelessWidget {
  const _Fields({
    required this.state,
    required this.form,
    required this.nameController,
  });

  final HabitFormState state;
  final HabitFormController form;
  final TextEditingController nameController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = state.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormTextField(
          label: l10n.habitFormNameLabel,
          hint: l10n.habitFormNameHint,
          controller: nameController,
          maxLength: maxHabitNameLength,
          onChanged: form.setName,
        ),
        const SizedBox(height: Spacing.x2),
        FormSection(
          label: l10n.habitFormColorLabel,
          child: Row(
            children: [
              for (final (index, hue) in HabitHue.values.indexed) ...[
                if (index > 0) const SizedBox(width: Spacing.md),
                Expanded(
                  child: HueSwatch(
                    hue: hue,
                    label: hue.label(l10n),
                    selected: draft.hue == hue,
                    onTap: () => form.setHue(hue),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Spacing.x2),
        FormSection(
          label: l10n.habitFormIconLabel,
          child: Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final icon in AppIcons.picker)
                IconCell(
                  icon: icon,
                  selected: draft.icon == icon,
                  semanticLabel: l10n.iconName(icon),
                  onTap: () => form.setIcon(icon),
                ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.x2),
        FormSection(
          label: l10n.habitFormDifficultyLabel,
          child: _DifficultyOptions(
            selected: draft.difficulty,
            onSelected: form.setDifficulty,
          ),
        ),
        const SizedBox(height: Spacing.x2),
        FormSection(
          label: l10n.habitFormFrequencyLabel,
          child: Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              for (final frequency in Frequency.values)
                OptionChip(
                  label: frequency.label(l10n),
                  selected: draft.frequency == frequency,
                  onTap: () => form.setFrequency(frequency),
                ),
            ],
          ),
        ),
        if (state.showsFrequencyNote) ...[
          const SizedBox(height: Spacing.md),
          InfoNote(text: l10n.habitFormFrequencyNote),
        ],
        const SizedBox(height: Spacing.x2),
        InfoNote(text: l10n.habitFormExpNote),
      ],
    );
  }
}

/// The three difficulties, two to a row.
class _DifficultyOptions extends StatelessWidget {
  const _DifficultyOptions({required this.selected, required this.onSelected});

  final Difficulty selected;
  final ValueChanged<Difficulty> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - Spacing.md) / 2;
        return Wrap(
          spacing: Spacing.md,
          runSpacing: Spacing.md,
          children: [
            for (final difficulty in Difficulty.values)
              SizedBox(
                width: width,
                child: DifficultyOption(
                  icon: difficulty.icon,
                  label: difficulty.label(l10n),
                  exp: l10n.habitFormExpValue(difficulty.exp),
                  hint: difficulty.hint(l10n),
                  selected: selected == difficulty,
                  onTap: () => onSelected(difficulty),
                ),
              ),
          ],
        );
      },
    );
  }
}

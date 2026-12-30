import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/game_config.dart';
import 'package:levelup/domain/reward_text.dart';
import 'package:levelup/state/reward_form.dart';
import 'package:levelup/state/reward_providers.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/atoms/form_text_field.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/reward_labels.dart';
import 'package:levelup/ui/molecules/form_section.dart';
import 'package:levelup/ui/molecules/info_note.dart';
import 'package:levelup/ui/molecules/tier_option.dart';
import 'package:levelup/ui/organisms/confirm_dialog.dart';
import 'package:levelup/ui/organisms/form_header.dart';
import 'package:levelup/ui/organisms/form_message.dart';

/// Form that creates a reward ([rewardId] null) or edits the reward
/// [rewardId]: name, optional note and rarity, with the level ups the rarity
/// asks for. When editing it also offers to delete the reward. Cancel (or the
/// system back) asks before leaving when something changed. [onClose] leaves
/// the form.
///
/// An unknown id, a reward already unlocked or one that does not load shows a
/// message with a button to close instead of the form.
class RewardFormScreen extends ConsumerStatefulWidget {
  const RewardFormScreen({required this.onClose, this.rewardId, super.key});

  final String? rewardId;
  final VoidCallback onClose;

  @override
  ConsumerState<RewardFormScreen> createState() => _RewardFormScreenState();
}

class _RewardFormScreenState extends ConsumerState<RewardFormScreen> {
  /// Set once the reward loaded: from then on the form stays up even when the
  /// reward leaves the shop (deleted from here, or elsewhere), until
  /// [onClose] runs. If it is gone, saving or deleting says so (see
  /// [RewardFormState.failure]) and the user keeps what they typed.
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final id = widget.rewardId;
    if (id == null || _opened) {
      return _FormBody(rewardId: id, onClose: widget.onClose);
    }
    final l10n = context.l10n;
    return ref
        .watch(rewardProvider(id))
        .when(
          data: (reward) {
            if (reward == null) {
              return FormMessage(
                text: l10n.rewardFormNotFound,
                onClose: widget.onClose,
              );
            }
            _opened = true;
            return _FormBody(rewardId: id, onClose: widget.onClose);
          },
          error: (_, _) => FormMessage(
            text: l10n.rewardFormLoadError,
            onClose: widget.onClose,
          ),
          loading: () => Scaffold(backgroundColor: context.colors.bg),
        );
  }
}

class _FormBody extends ConsumerStatefulWidget {
  const _FormBody({required this.onClose, this.rewardId});

  final String? rewardId;
  final VoidCallback onClose;

  @override
  ConsumerState<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends ConsumerState<_FormBody> {
  late final TextEditingController _name;
  late final TextEditingController _note;

  late final _provider = rewardFormControllerProvider(widget.rewardId);

  @override
  void initState() {
    super.initState();
    final draft = ref.read(_provider).draft;
    _name = TextEditingController(text: draft.name);
    _note = TextEditingController(text: draft.note);
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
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
        .save(fallbackName: context.l10n.rewardFormTitleNew);
    if (saved && mounted) widget.onClose();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.rewardFormDeleteTitle,
      body: l10n.rewardFormDeleteBody,
      keepLabel: l10n.rewardFormDeleteKeep,
      confirmLabel: l10n.rewardFormDeleteConfirm,
    );
    if (!confirmed || !mounted) return;
    final deleted = await ref.read(_provider.notifier).delete();
    if (deleted && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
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
                cancelLabel: l10n.rewardFormCancel,
                title: state.isEditing
                    ? l10n.rewardFormTitleEdit
                    : l10n.rewardFormTitleNew,
                saveLabel: l10n.rewardFormSave,
                onCancel: _requestClose,
                onSave: state.saving || state.failure == RewardFormFailure.gone
                    ? null
                    : _save,
              ),
              if (state.failure case final failure?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    Spacing.xs,
                    Spacing.lg,
                    Spacing.sm,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: InfoNote(
                      icon: 'lock',
                      text: switch (failure) {
                        RewardFormFailure.gone => l10n.rewardFormNotFound,
                        RewardFormFailure.other => l10n.rewardFormActionError,
                      },
                    ),
                  ),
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
                      form: ref.read(_provider.notifier),
                      nameController: _name,
                      noteController: _note,
                      onDelete: _delete,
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

/// The fields of the form, from the name to the delete button.
class _Fields extends StatelessWidget {
  const _Fields({
    required this.state,
    required this.form,
    required this.nameController,
    required this.noteController,
    required this.onDelete,
  });

  final RewardFormState state;
  final RewardFormController form;
  final TextEditingController nameController;
  final TextEditingController noteController;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormTextField(
          label: l10n.rewardFormNameLabel,
          hint: l10n.rewardFormNameHint,
          controller: nameController,
          maxLength: maxRewardNameLength,
          onChanged: form.setName,
          enabled: !state.saving,
        ),
        const SizedBox(height: Spacing.x2),
        FormTextField(
          label: l10n.rewardFormNoteLabel,
          hint: l10n.rewardFormNoteHint,
          controller: noteController,
          maxLength: maxRewardNoteLength,
          onChanged: form.setNote,
          enabled: !state.saving,
        ),
        const SizedBox(height: Spacing.x2),
        FormSection(
          label: l10n.rewardFormTierLabel,
          child: Column(
            children: [
              for (final (index, tier) in RewardTier.values.indexed) ...[
                if (index > 0) const SizedBox(height: Spacing.sm),
                TierOption(
                  label: tier.label(l10n),
                  cost: l10n.rewardFormTierCost(tier.cost),
                  selected: state.draft.tier == tier,
                  onTap: () => form.setTier(tier),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        InfoNote(
          text: l10n.rewardFormLevelsNote(
            state.levelsNeeded,
            GameConfig.standard.rpPerLevel,
          ),
        ),
        if (state.isEditing && state.failure != RewardFormFailure.gone) ...[
          const SizedBox(height: Spacing.x2),
          AppButton(
            label: l10n.rewardFormDelete,
            variant: AppButtonVariant.destructive,
            onTap: onDelete,
          ),
        ],
      ],
    );
  }
}

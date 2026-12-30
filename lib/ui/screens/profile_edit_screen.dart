import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/hero_name.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/profile_actions.dart';
import 'package:levelup/theme/icons.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/form_text_field.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/info_note.dart';
import 'package:levelup/ui/organisms/avatar_picker.dart';
import 'package:levelup/ui/organisms/form_header.dart';
import 'package:material_ui/material_ui.dart';

/// The form that changes the name and the avatar of the hero.
class ProfileEditScreen extends ConsumerWidget {
  const ProfileEditScreen({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = ref.watch(heroProvider).value;
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: hero == null
            ? const Center(child: CircularProgressIndicator())
            : _Form(hero: hero, onClose: onClose),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.hero, required this.onClose});

  final GameHero hero;
  final VoidCallback onClose;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _name = TextEditingController(text: widget.hero.name ?? '');
  late AvatarMode _mode = widget.hero.avatarMode;
  late String _icon = widget.hero.avatarIcon ?? AppIcons.defaultHabit;
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await ref
        .read(profileActionsProvider)
        .save(
          heroId: widget.hero.id,
          name: _name.text,
          avatarMode: _mode,
          avatarIcon: _icon,
        );
    if (!mounted) return;
    if (saved) return widget.onClose();
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        FormHeader(
          cancelLabel: l10n.habitFormCancel,
          title: l10n.profileEditTitle,
          saveLabel: l10n.habitFormSave,
          onCancel: widget.onClose,
          onSave: _saving ? null : _save,
        ),
        if (_failed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Semantics(
              liveRegion: true,
              child: InfoNote(icon: 'lock', text: l10n.profileEditSaveError),
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              AvatarPicker(
                name: cleanHeroName(_name.text) ?? l10n.heroFallbackName,
                mode: _mode,
                icon: _icon,
                onModeChanged: (mode) => setState(() => _mode = mode),
                onIconChanged: (icon) => setState(() => _icon = icon),
              ),
              const SizedBox(height: Spacing.x2),
              FormTextField(
                label: l10n.registerNameLabel,
                hint: l10n.registerNameHint,
                controller: _name,
                maxLength: maxHeroNameLength,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

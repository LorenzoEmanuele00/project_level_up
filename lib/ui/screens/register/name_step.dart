import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/hero_name.dart';
import 'package:levelup/state/register_controller.dart';
import 'package:levelup/ui/atoms/form_text_field.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Step 1: the optional name of the hero.
class NameStep extends ConsumerStatefulWidget {
  const NameStep({super.key});

  @override
  ConsumerState<NameStep> createState() => _NameStepState();
}

class _NameStepState extends ConsumerState<NameStep> {
  late final _name = TextEditingController(
    text: ref.read(registerControllerProvider).name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormTextField(
    label: context.l10n.registerNameLabel,
    hint: context.l10n.registerNameHint,
    controller: _name,
    maxLength: maxHeroNameLength,
    large: true,
    onChanged: ref.read(registerControllerProvider.notifier).setName,
  );
}

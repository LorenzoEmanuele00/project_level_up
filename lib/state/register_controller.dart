import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/class_presets.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/hero_name.dart';
import 'package:levelup/domain/starter_habits.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/onboarding_controller.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:levelup/theme/icons.dart';

/// What the user chose so far in the registration. It lives in memory only:
/// nothing is stored before the last step.
@immutable
class RegisterState {
  const RegisterState({
    this.step = 1,
    this.name = '',
    this.avatarMode = AvatarMode.initial,
    this.avatarIcon = AppIcons.defaultHabit,
    this.accentChosenByHand = false,
    this.heroClass,
    this.habits = const {},
    this.habitsChosenByHand = false,
    this.saving = false,
    this.failed = false,
  });

  static const stepCount = 5;

  /// Current step, from 1 to [stepCount].
  final int step;

  /// The name as typed; it is cleaned when saved.
  final String name;

  final AvatarMode avatarMode;

  /// The icon picked; saved only in [AvatarMode.icon].
  final String avatarIcon;

  /// The user picked a colour: a class no longer changes it.
  final bool accentChosenByHand;

  final HeroClass? heroClass;

  /// The starter habits selected, unmodifiable.
  final Set<StarterHabit> habits;

  /// The user touched the habits: a class no longer changes them.
  final bool habitsChosenByHand;

  /// The hero is being saved, or was saved: the draft is closed.
  final bool saving;

  /// The last attempt to save failed.
  final bool failed;

  RegisterState copyWith({
    int? step,
    String? name,
    AvatarMode? avatarMode,
    String? avatarIcon,
    bool? accentChosenByHand,
    Set<StarterHabit>? habits,
    bool? habitsChosenByHand,
    bool? saving,
    bool? failed,
  }) => RegisterState(
    heroClass: heroClass,
    step: step ?? this.step,
    name: name ?? this.name,
    avatarMode: avatarMode ?? this.avatarMode,
    avatarIcon: avatarIcon ?? this.avatarIcon,
    accentChosenByHand: accentChosenByHand ?? this.accentChosenByHand,
    habits: habits ?? this.habits,
    habitsChosenByHand: habitsChosenByHand ?? this.habitsChosenByHand,
    saving: saving ?? this.saving,
    failed: failed ?? this.failed,
  );

  /// A copy with [heroClass], which may be null (`copyWith` cannot clear it).
  RegisterState withClass(HeroClass? heroClass) => RegisterState(
    step: step,
    name: name,
    avatarMode: avatarMode,
    avatarIcon: avatarIcon,
    accentChosenByHand: accentChosenByHand,
    heroClass: heroClass,
    habits: habits,
    habitsChosenByHand: habitsChosenByHand,
    saving: saving,
    failed: failed,
  );
}

/// Holds the draft of the registration and creates the hero at the end.
class RegisterController extends Notifier<RegisterState> {
  @override
  RegisterState build() => const RegisterState();

  void setName(String name) => _edit((s) => s.copyWith(name: name));

  void setAvatarMode(AvatarMode mode) =>
      _edit((s) => s.copyWith(avatarMode: mode));

  void setAvatarIcon(String icon) => _edit((s) => s.copyWith(avatarIcon: icon));

  /// Changes the accent of the whole app, at once. With no hero yet the theme
  /// keeps it in memory; [register] saves it.
  void chooseAccent(AccentKey accent) {
    if (state.saving) return;
    state = state.copyWith(accentChosenByHand: true);
    _setAccent(accent);
  }

  void _setAccent(AccentKey accent) =>
      unawaited(ref.read(themeSettingsProvider.notifier).setAccent(accent));

  /// Chooses [heroClass], or removes it when it is the chosen one. Its accent
  /// and habits (the defaults, with no class) apply only to what the user did
  /// not choose by hand.
  void chooseClass(HeroClass heroClass) {
    if (state.saving) return;
    final chosen = state.heroClass == heroClass ? null : heroClass;
    final preset = chosen == null ? null : presetOf(chosen);
    state = state
        .withClass(chosen)
        .copyWith(
          habits: state.habitsChosenByHand
              ? null
              : preset?.habits ?? const <StarterHabit>{},
        );
    if (!state.accentChosenByHand) {
      _setAccent(preset?.accent ?? ThemeSettings.defaults.accent);
    }
  }

  void toggleHabit(StarterHabit habit) => _edit(
    (s) => s.copyWith(
      habits: Set.unmodifiable(
        s.habits.contains(habit)
            ? s.habits.difference({habit})
            : {...s.habits, habit},
      ),
      habitsChosenByHand: true,
    ),
  );

  void next() => _goTo(state.step + 1);

  void back() => _goTo(state.step - 1);

  void _goTo(int step) =>
      _edit((s) => s.copyWith(step: step.clamp(1, RegisterState.stepCount)));

  /// Ignored once the draft was sent to the repository.
  void _edit(RegisterState Function(RegisterState state) change) {
    if (state.saving) return;
    state = change(state);
  }

  /// Creates the hero from the draft, with the habits named by [habitName]
  /// (in the language of the moment). A second call while saving, or after it
  /// succeeded, is ignored. A failure is reported to [FlutterError] and keeps
  /// the draft, so it can be tried again.
  Future<void> register({
    required String Function(StarterHabit habit) habitName,
  }) async {
    if (state.saving) return;
    state = state.copyWith(saving: true, failed: false);
    // Read now: this screen, and its draft, can be gone before the save ends.
    final onboarding = ref.read(onboardingControllerProvider.notifier);
    var saved = false;
    try {
      final settings = ref.read(themeSettingsProvider);
      await ref
          .read(gameRepositoryProvider)
          .createHeroWithHabits(
            name: cleanHeroName(state.name),
            heroClass: state.heroClass,
            avatarMode: state.avatarMode,
            avatarIcon: state.avatarMode == AvatarMode.icon
                ? state.avatarIcon
                : null,
            accent: settings.accent,
            theme: settings.themeKey,
            now: ref.read(clockProvider)(),
            habits: [
              for (final habit in habitsToCreate(state.habits))
                (
                  name: habitName(habit),
                  icon: habit.icon,
                  difficulty: habit.difficulty,
                  frequency: habit.frequency,
                  hue: habit.hue,
                ),
            ],
          );
      saved = true;
      onboarding.start();
    } on HeroAlreadyExistsException {
      // There is nothing left to register: the router leaves this screen.
      saved = true;
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          // The raw error can quote the hero name.
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'registration',
          context: ErrorDescription('while creating the hero'),
        ),
      );
    } finally {
      // Also after an `Error`, which is not caught: the button works again.
      if (!saved && ref.mounted) {
        state = state.copyWith(saving: false, failed: true);
      }
    }
  }
}

/// Dropped when the registration leaves the screen, so no draft outlives it.
final registerControllerProvider =
    NotifierProvider.autoDispose<RegisterController, RegisterState>(
      RegisterController.new,
    );

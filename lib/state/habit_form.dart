import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/habit_name.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/habit_providers.dart';
import 'package:levelup/theme/icons.dart';

/// What the habit form holds while the user edits it. [name] is the text as
/// typed: it is cleaned only when saved.
@immutable
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.icon,
    required this.difficulty,
    required this.frequency,
    required this.hue,
  });

  /// Values of a new habit.
  static const initial = HabitDraft(
    name: '',
    icon: AppIcons.defaultHabit,
    difficulty: Difficulty.medium,
    frequency: Frequency.daily,
    hue: HabitHue.teal,
  );

  /// The saved values of [habit].
  factory HabitDraft.fromHabit(Habit habit) => HabitDraft(
    name: habit.name,
    icon: habit.icon,
    difficulty: habit.difficulty,
    frequency: habit.frequency,
    hue: habit.hue,
  );

  final String name;
  final String icon;
  final Difficulty difficulty;
  final Frequency frequency;
  final HabitHue hue;

  HabitDraft copyWith({
    String? name,
    String? icon,
    Difficulty? difficulty,
    Frequency? frequency,
    HabitHue? hue,
  }) => HabitDraft(
    name: name ?? this.name,
    icon: icon ?? this.icon,
    difficulty: difficulty ?? this.difficulty,
    frequency: frequency ?? this.frequency,
    hue: hue ?? this.hue,
  );

  @override
  bool operator ==(Object other) =>
      other is HabitDraft &&
      other.name == name &&
      other.icon == icon &&
      other.difficulty == difficulty &&
      other.frequency == frequency &&
      other.hue == hue;

  @override
  int get hashCode => Object.hash(name, icon, difficulty, frequency, hue);
}

/// State of the habit form: the draft, the values it started from and
/// whether a save is running.
@immutable
class HabitFormState {
  const HabitFormState({
    required this.draft,
    required this.initial,
    required this.isEditing,
    this.saving = false,
  });

  final HabitDraft draft;

  /// The values the form opened with: the defaults, or the saved habit.
  final HabitDraft initial;

  /// True when the form edits a habit, false when it creates one.
  final bool isEditing;
  final bool saving;

  /// Whether the user changed something (asks to confirm before leaving).
  bool get hasChanges => draft != initial;

  /// Whether to warn that the new frequency also counts for the current week:
  /// only when editing a habit and its frequency is different from the saved
  /// one.
  bool get showsFrequencyNote =>
      isEditing && draft.frequency != initial.frequency;

  HabitFormState copyWith({HabitDraft? draft, bool? saving}) => HabitFormState(
    draft: draft ?? this.draft,
    initial: initial,
    isEditing: isEditing,
    saving: saving ?? this.saving,
  );
}

/// Holds the habit form: [habitId] null creates a habit, an id edits that
/// habit. The saved habit is read once, when the form opens, so later changes
/// to it do not overwrite what the user is typing.
class HabitFormController extends Notifier<HabitFormState> {
  HabitFormController(this.habitId);

  final String? habitId;

  @override
  HabitFormState build() {
    final id = habitId;
    final habit = id == null ? null : ref.read(habitProvider(id)).value;
    final start = habit == null
        ? HabitDraft.initial
        : HabitDraft.fromHabit(habit);
    return HabitFormState(draft: start, initial: start, isEditing: id != null);
  }

  void setName(String name) => _change((d) => d.copyWith(name: name));

  void setIcon(String icon) => _change((d) => d.copyWith(icon: icon));

  void setDifficulty(Difficulty difficulty) =>
      _change((d) => d.copyWith(difficulty: difficulty));

  void setFrequency(Frequency frequency) =>
      _change((d) => d.copyWith(frequency: frequency));

  void setHue(HabitHue hue) => _change((d) => d.copyWith(hue: hue));

  /// Applies an edit to the draft. While a save is running the draft is the
  /// one already sent to the repository, so edits are ignored: they would be
  /// shown on screen but never saved.
  void _change(HabitDraft Function(HabitDraft draft) edit) {
    if (state.saving) return;
    state = state.copyWith(draft: edit(state.draft));
  }

  /// Saves the habit; [fallbackName] is used when the name is empty (the
  /// screen passes the localized "new habit").
  ///
  /// False when it did not save: a save already running (a double tap is
  /// ignored) or a failure, which is reported to [FlutterError] so a button
  /// handler never leaves an unhandled error behind.
  Future<bool> save({required String fallbackName}) async {
    if (state.saving) return false;
    state = state.copyWith(saving: true);
    final draft = state.draft;
    final name = cleanHabitName(draft.name) ?? fallbackName;
    try {
      final repository = ref.read(gameRepositoryProvider);
      final now = ref.read(clockProvider)();
      final id = habitId;
      if (id == null) {
        final hero = await ref.read(heroProvider.future);
        if (hero == null) {
          throw StateError('Cannot create a habit before a hero exists.');
        }
        await repository.createHabit(
          heroId: hero.id,
          name: name,
          icon: draft.icon,
          difficulty: draft.difficulty,
          frequency: draft.frequency,
          hue: draft.hue,
          now: now,
        );
      } else {
        await repository.updateHabit(
          habitId: id,
          name: name,
          icon: draft.icon,
          difficulty: draft.difficulty,
          frequency: draft.frequency,
          hue: draft.hue,
          now: now,
        );
      }
      return true;
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while saving a habit'),
        ),
      );
      ref.read(errorNoticeProvider.notifier).show(ErrorNotice.habitSave);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}

/// The form of the habit [habitId], or of a new habit when it is null.
final habitFormControllerProvider = NotifierProvider.autoDispose
    .family<HabitFormController, HabitFormState, String?>(
      HabitFormController.new,
    );

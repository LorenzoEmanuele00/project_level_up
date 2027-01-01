import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/game_rules.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/reward_text.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reward_providers.dart';

/// What the reward form holds while the user edits it. [name] and [note] are
/// the text as typed: they are cleaned only when saved.
@immutable
class RewardDraft {
  const RewardDraft({
    required this.name,
    required this.note,
    required this.tier,
  });

  /// Values of a new reward.
  static const initial = RewardDraft(
    name: '',
    note: '',
    tier: RewardTier.medium,
  );

  /// The saved values of [reward].
  factory RewardDraft.fromReward(Reward reward) => RewardDraft(
    name: reward.name,
    note: reward.note ?? '',
    tier: reward.tier,
  );

  final String name;
  final String note;
  final RewardTier tier;

  RewardDraft copyWith({String? name, String? note, RewardTier? tier}) =>
      RewardDraft(
        name: name ?? this.name,
        note: note ?? this.note,
        tier: tier ?? this.tier,
      );

  @override
  bool operator ==(Object other) =>
      other is RewardDraft &&
      other.name == name &&
      other.note == note &&
      other.tier == tier;

  @override
  int get hashCode => Object.hash(name, note, tier);
}

/// Why the last save or delete did not go through.
enum RewardFormFailure {
  /// The reward no longer exists or was unlocked meanwhile: trying again
  /// cannot work.
  gone,

  /// Any other error (it is also reported to [FlutterError]): trying again
  /// may work.
  other,
}

/// State of the reward form: the draft, the values it started from, whether
/// a save or a delete is running and why the last one failed.
@immutable
class RewardFormState {
  const RewardFormState({
    required this.draft,
    required this.initial,
    required this.isEditing,
    this.saving = false,
    this.failure,
  });

  final RewardDraft draft;

  /// The values the form opened with: the defaults, or the saved reward.
  final RewardDraft initial;

  /// True when the form edits a reward, false when it creates one.
  final bool isEditing;

  /// A save or a delete is running.
  final bool saving;

  /// Why the last save or delete failed; null until one does, and again as
  /// soon as the user edits or tries again.
  final RewardFormFailure? failure;

  /// Whether the user changed something (asks to confirm before leaving).
  /// Text is compared as it would be saved, so spaces alone are no change.
  bool get hasChanges =>
      cleanRewardName(draft.name) != cleanRewardName(initial.name) ||
      cleanRewardNote(draft.note) != cleanRewardNote(initial.note) ||
      draft.tier != initial.tier;

  /// Level ups needed to earn the cost of the chosen rarity.
  int get levelsNeeded => levelsNeededFor(draft.tier.cost);

  /// A copy with the given fields changed. [failure] is replaced only when
  /// [setFailure] is true, so null can clear it.
  RewardFormState copyWith({
    RewardDraft? draft,
    bool? saving,
    bool setFailure = false,
    RewardFormFailure? failure,
  }) => RewardFormState(
    draft: draft ?? this.draft,
    initial: initial,
    isEditing: isEditing,
    saving: saving ?? this.saving,
    failure: setFailure ? failure : this.failure,
  );
}

/// Holds the reward form: [rewardId] null creates a reward, an id edits that
/// reward. The saved reward is read once, when the form opens, so later
/// changes to it do not overwrite what the user is typing.
class RewardFormController extends Notifier<RewardFormState> {
  RewardFormController(this.rewardId);

  final String? rewardId;

  @override
  RewardFormState build() {
    final id = rewardId;
    final reward = id == null ? null : ref.read(rewardProvider(id)).value;
    final start = reward == null
        ? RewardDraft.initial
        : RewardDraft.fromReward(reward);
    return RewardFormState(draft: start, initial: start, isEditing: id != null);
  }

  void setName(String name) => _change((d) => d.copyWith(name: name));

  void setNote(String note) => _change((d) => d.copyWith(note: note));

  void setTier(RewardTier tier) => _change((d) => d.copyWith(tier: tier));

  /// Applies an edit to the draft. While a save is running the draft is the
  /// one already sent to the repository, so edits are ignored: they would be
  /// shown on screen but never saved.
  void _change(RewardDraft Function(RewardDraft draft) edit) {
    if (state.saving) return;
    state = state.copyWith(draft: edit(state.draft), setFailure: true);
  }

  /// Saves the reward; [fallbackName] is used when the name is empty (the
  /// screen passes the localized "new reward").
  ///
  /// False when it did not save: a save already running (a double tap is
  /// ignored) or a failure, which is reported to [FlutterError] so a button
  /// handler never leaves an unhandled error behind, and kept in
  /// [RewardFormState.failure] for the screen to tell the user.
  Future<bool> save({required String fallbackName}) => _run('saving', () async {
    final draft = state.draft;
    final repository = ref.read(gameRepositoryProvider);
    final now = ref.read(clockProvider)();
    final name = cleanRewardName(draft.name) ?? fallbackName;
    final note = cleanRewardNote(draft.note);
    final id = rewardId;
    if (id != null) {
      await repository.updateReward(
        rewardId: id,
        name: name,
        note: note,
        tier: draft.tier,
        now: now,
      );
      return;
    }
    final hero = await ref.read(heroProvider.future);
    if (hero == null) {
      throw StateError('Cannot create a reward before a hero exists.');
    }
    await repository.createReward(
      heroId: hero.id,
      name: name,
      note: note,
      tier: draft.tier,
      now: now,
    );
  });

  /// Deletes the reward being edited. False for a new reward, while another
  /// save or delete is running, or on a failure (reported like [save]).
  Future<bool> delete() {
    final id = rewardId;
    if (id == null) return Future.value(false);
    return _run(
      'deleting',
      () => ref
          .read(gameRepositoryProvider)
          .deleteReward(id, ref.read(clockProvider)()),
    );
  }

  /// Runs [action] with [RewardFormState.saving] on; one at a time.
  Future<bool> _run(String what, Future<void> Function() action) async {
    if (state.saving) return false;
    state = state.copyWith(saving: true, setFailure: true);
    try {
      await action();
      return true;
    } on Object catch (error, stackTrace) {
      final failure = switch (error) {
        EntityNotFoundException() ||
        RewardAlreadyRedeemedException() => RewardFormFailure.gone,
        _ => RewardFormFailure.other,
      };
      if (ref.mounted) {
        state = state.copyWith(setFailure: true, failure: failure);
      }
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while $what a reward'),
        ),
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}

/// The form of the reward [rewardId], or of a new reward when it is null.
final rewardFormControllerProvider = NotifierProvider.autoDispose
    .family<RewardFormController, RewardFormState, String?>(
      RewardFormController.new,
    );

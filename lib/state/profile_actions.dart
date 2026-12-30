import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/hero_name.dart';
import 'package:levelup/state/game_providers.dart';

/// Saves the name and avatar of the hero.
class ProfileActions {
  const ProfileActions(this._ref);

  final Ref _ref;

  /// False when the save failed (the error is reported). The name is cleaned
  /// as at the registration, and the icon is kept only if it is shown.
  Future<bool> save({
    required String heroId,
    required String name,
    required AvatarMode avatarMode,
    required String avatarIcon,
  }) async {
    try {
      await _ref
          .read(gameRepositoryProvider)
          .updateHeroProfile(
            heroId: heroId,
            name: cleanHeroName(name),
            avatarMode: avatarMode,
            avatarIcon: avatarMode == AvatarMode.icon ? avatarIcon : null,
            now: _ref.read(clockProvider)(),
          );
      return true;
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while saving the profile'),
        ),
      );
      return false;
    }
  }
}

final profileActionsProvider = Provider<ProfileActions>(ProfileActions.new);

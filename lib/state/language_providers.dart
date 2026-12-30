import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/state/game_providers.dart';

/// The language chosen for the app; null to follow the device.
final languageProvider = StreamProvider<AppLanguage?>(
  (ref) => ref.watch(gameRepositoryProvider).watchLanguage(),
);

/// Saves the language. A failure is reported and leaves the old one.
class LanguageActions {
  const LanguageActions(this._ref);

  final Ref _ref;

  Future<void> choose(AppLanguage? language) async {
    try {
      await _ref
          .read(gameRepositoryProvider)
          .updateLanguage(language, now: _ref.read(clockProvider)());
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while saving the language'),
        ),
      );
    }
  }
}

final languageActionsProvider = Provider<LanguageActions>(LanguageActions.new);

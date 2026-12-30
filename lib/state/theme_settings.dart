import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';

/// Theme choice of the user: light/dark and accent.
@immutable
class ThemeSettings {
  const ThemeSettings({required this.brightness, required this.accent});

  /// The settings saved on [hero].
  factory ThemeSettings.fromHero(GameHero hero) => ThemeSettings(
    brightness: hero.theme == ThemeKey.dark
        ? Brightness.dark
        : Brightness.light,
    accent: hero.accent,
  );

  /// What the app shows while there is no hero.
  static const defaults = ThemeSettings(
    brightness: Brightness.light,
    accent: AccentKey.terracotta,
  );

  final Brightness brightness;
  final AccentKey accent;

  /// The key under which [brightness] is stored on the hero.
  ThemeKey get themeKey =>
      brightness == Brightness.dark ? ThemeKey.dark : ThemeKey.light;

  ThemeSettings copyWith({Brightness? brightness, AccentKey? accent}) =>
      ThemeSettings(
        brightness: brightness ?? this.brightness,
        accent: accent ?? this.accent,
      );

  @override
  bool operator ==(Object other) =>
      other is ThemeSettings &&
      other.brightness == brightness &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(brightness, accent);
}

/// Follows the accent and theme saved on the hero. A change shows at once
/// and is then saved; if the latest save fails the values saved on the hero
/// come back and the error is reported.
///
/// Changes may overlap: every save carries the whole settings and saves run
/// in order, so only the latest one decides what stays. While a save is pending the choice is
/// kept even if the hero changes for other reasons (e.g. EXP gained).
///
/// With no hero (only before the first launch completes) a change lives in
/// memory only: there is nothing to save it on.
class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  /// The choice not saved yet; null when nothing is pending.
  ThemeSettings? _unsaved;

  /// Counts the changes, to tell the latest one.
  int _latest = 0;

  /// The end of the writes started so far. Writes run one after the other,
  /// so the last one started is also the last one applied: each carries the
  /// whole settings and an older one finishing late must not overwrite it.
  Future<void> _writes = Future.value();

  @override
  ThemeSettings build() {
    final unsaved = _unsaved;
    if (unsaved != null) return unsaved;
    final hero = ref.watch(heroProvider).value;
    return hero == null ? ThemeSettings.defaults : ThemeSettings.fromHero(hero);
  }

  Future<void> setAccent(AccentKey accent) =>
      _apply(state.copyWith(accent: accent));

  Future<void> setBrightness(Brightness brightness) =>
      _apply(state.copyWith(brightness: brightness));

  Future<void> _apply(ThemeSettings next) async {
    final change = ++_latest;
    final hero = ref.read(heroProvider).value;
    state = next;
    if (hero == null) return;
    _unsaved = next;
    final repository = ref.read(gameRepositoryProvider);
    final now = ref.read(clockProvider)();
    final write = _writes.then(
      (_) => repository.updateHeroAppearance(
        heroId: hero.id,
        accent: next.accent,
        theme: next.themeKey,
        now: now,
      ),
    );
    _writes = write.then<void>((_) {}, onError: (Object _) {});
    var failed = false;
    try {
      await write;
    } on Object catch (error, stackTrace) {
      failed = true;
      _report(error, stackTrace);
    }
    if (!ref.mounted || change != _latest) return;
    _unsaved = null;
    // After a failure the values saved on the hero come back. After a
    // success `state` is already right and the hero stream confirms it.
    if (failed) ref.invalidateSelf();
  }

  void _report(Object error, StackTrace stackTrace) => FlutterError.reportError(
    FlutterErrorDetails(
      exception: sanitizedError(error),
      stack: stackTrace,
      library: 'theme settings',
      context: ErrorDescription('while saving the accent and theme'),
    ),
  );
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
      ThemeSettingsNotifier.new,
    );

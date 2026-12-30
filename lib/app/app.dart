import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/app/day_refresher.dart';
import 'package:levelup/app/localization_delegates.dart';
import 'package:levelup/app/reminder_syncer.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/state/language_providers.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/overlays/feedback_overlay_host.dart';
import 'package:material_ui/material_ui.dart';

class LevelUpApp extends ConsumerWidget {
  const LevelUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(themeSettingsProvider);
    final router = ref.watch(routerProvider);
    final language = ref.watch(languageProvider).value;

    return DayRefresher(
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: language == null ? null : Locale(language.name),
        debugShowCheckedModeBanner: false,
        theme: buildTheme(settings.brightness, settings.accent),
        routerConfig: router,
        builder: (context, child) => ReminderSyncer(
          child: FeedbackOverlayHost(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}

import 'package:levelup/app/localization_delegates.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/molecules/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// Shown instead of the app when it cannot start. The saved theme and accent
/// cannot be read then, so it follows the device and the default accent.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({required this.onRetry, super.key});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, AccentKey.terracotta),
      darkTheme: buildTheme(Brightness.dark, AccentKey.terracotta),
      home: _StartupError(onRetry: onRetry),
    );
  }
}

class _StartupError extends StatefulWidget {
  const _StartupError({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  State<_StartupError> createState() => _StartupErrorState();
}

class _StartupErrorState extends State<_StartupError> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    try {
      await widget.onRetry();
    } finally {
      // A retry that works replaces this screen.
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: Spacing.md,
              children: [
                EmptyState(
                  title: l10n.startupErrorTitle,
                  subtitle: l10n.startupErrorMessage,
                ),
                AppButton(
                  label: l10n.startupErrorRetry,
                  onTap: _retrying ? null : _retry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

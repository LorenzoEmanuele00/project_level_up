import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/ui/molecules/settings_row.dart';
import 'package:levelup/ui/screens/profile_sheet.dart';
import 'package:levelup/ui/screens/settings_sheet.dart';
import 'package:material_ui/material_ui.dart' show LicensePage;

import '../../helpers/app_fixture.dart';

Future<AppFixture> _openSettings(
  WidgetTester tester, {
  Locale locale = const Locale('it'),
}) async {
  final f = AppFixture(tester);
  await f.seedHero();
  await f.pump(locale: locale);
  await tester.tap(
    find.bySemanticsLabel(RegExp('Apri il profilo|Open profile')),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.bySemanticsLabel(RegExp('Apri le impostazioni|Open settings')),
  );
  await tester.pumpAndSettle();
  return f;
}

void main() {
  testWidgets('opens from the gear of the Profile', (tester) async {
    await _openSettings(tester);

    expect(find.byType(SettingsSheet), findsOneWidget);
    expect(find.text('Impostazioni'), findsOneWidget);
  });

  testWidgets('the dark theme switch changes and saves the theme', (
    tester,
  ) async {
    final f = await _openSettings(tester);

    await tester.tap(find.widgetWithText(SettingsRow, 'Tema scuro'));
    await tester.pumpAndSettle();

    final saved = await tester.runAsync(() => f.repo.watchHero().first);
    expect(saved?.theme, ThemeKey.dark);
  });

  testWidgets('cloud sync and reminders are visible placeholders', (
    tester,
  ) async {
    await _openSettings(tester);

    expect(find.widgetWithText(SettingsRow, 'Sync cloud'), findsOneWidget);
    expect(find.text('Non attivo'), findsOneWidget);
    expect(
      find.widgetWithText(SettingsRow, 'Notifiche promemoria'),
      findsOneWidget,
    );
    expect(find.text('08:00, 20:00'), findsOneWidget);
  });

  testWidgets('the credits credit Streamline and Space Mono', (tester) async {
    await _openSettings(tester);

    await tester.scrollUntilVisible(
      find.textContaining('Space Mono'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Crediti'), findsOneWidget);
    expect(find.textContaining('Streamline'), findsOneWidget);
    expect(find.textContaining('CC BY 4.0'), findsOneWidget);
    expect(
      find.textContaining('github.com/webalys-hq/streamline-vectors'),
      findsOneWidget,
    );
    expect(find.textContaining('SIL Open Font License'), findsOneWidget);
  });

  testWidgets('open source licences open the licence page', (tester) async {
    await _openSettings(tester);
    await tester.scrollUntilVisible(
      find.text('Licenze open source'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(find.text('Licenze open source'));
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('the chevron goes back to the Profile', (tester) async {
    await _openSettings(tester);

    await tester.tap(find.bySemanticsLabel('Chiudi'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsSheet), findsNothing);
    expect(find.byType(ProfileSheet), findsOneWidget);
  });

  testWidgets('the sheet follows the language of the device', (tester) async {
    await _openSettings(tester, locale: const Locale('en'));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.widgetWithText(SettingsRow, 'Dark theme'), findsOneWidget);
    expect(find.text('Not active'), findsOneWidget);
  });
}

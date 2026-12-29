import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/molecules/settings_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _host(Widget row, {Brightness brightness = Brightness.light}) =>
    widgetHost(SizedBox(width: 340, child: row), brightness: brightness);

SettingsRow _toggle({bool value = true, ValueChanged<bool>? onChanged}) =>
    SettingsRow.toggle(
      label: 'Tema scuro',
      value: value,
      onChanged: onChanged ?? (_) {},
    );

void main() {
  group('SettingsRow.toggle', () {
    testWidgets('shows the label and the switch state', (tester) async {
      await tester.pumpWidget(_host(_toggle()));

      expect(find.text('Tema scuro'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });

    testWidgets('a tap anywhere on the row flips the value', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        _host(_toggle(value: false, onChanged: changes.add)),
      );

      await tester.tap(find.text('Tema scuro'));

      expect(changes, [true]);
    });

    testWidgets('the switch itself reports the new value once', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(_host(_toggle(onChanged: changes.add)));

      await tester.tap(find.byType(Switch));

      expect(changes, [false]);
    });

    testWidgets('is one semantic node with the toggled state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_toggle()));

      expect(
        tester.getSemantics(find.byType(SettingsRow)),
        matchesSemantics(
          label: 'Tema scuro',
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    });
  });

  group('SettingsRow.status', () {
    testWidgets('shows label and status without a switch', (tester) async {
      await tester.pumpWidget(
        _host(
          const SettingsRow.status(label: 'Sync cloud', status: 'Non attivo'),
        ),
      );

      expect(find.text('Sync cloud'), findsOneWidget);
      expect(find.text('Non attivo'), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('an active status is drawn in the green ink', (tester) async {
      await tester.pumpWidget(
        _host(
          const SettingsRow.status(
            label: 'Sync cloud',
            status: 'Attivo',
            active: true,
          ),
        ),
      );
      final colors = tester.element(find.byType(SettingsRow)).colors;

      final text = tester.widget<Text>(find.text('Attivo'));
      expect(text.style?.color, colors.hue(HabitHue.green).ink);
    });

    testWidgets('an inactive status is muted', (tester) async {
      await tester.pumpWidget(
        _host(
          const SettingsRow.status(label: 'Sync cloud', status: 'Non attivo'),
        ),
      );
      final colors = tester.element(find.byType(SettingsRow)).colors;

      final text = tester.widget<Text>(find.text('Non attivo'));
      expect(text.style?.color, colors.text3);
    });
  });

  group('SettingsRow.value', () {
    testWidgets('shows the value and reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          SettingsRow.value(
            label: 'Notifiche promemoria',
            value: '08:00, 20:00',
            onTap: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Notifiche promemoria'));

      expect(find.text('08:00, 20:00'), findsOneWidget);
      expect(taps, 1);
    });

    testWidgets('without a value it is a plain link row', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(SettingsRow.value(label: 'Crediti', onTap: () => taps++)),
      );

      await tester.tap(find.text('Crediti'));

      expect(taps, 1);
    });

    testWidgets('without onTap it is plain information, not a button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const SettingsRow.value(label: 'Notifiche', value: '08:00')),
      );

      expect(
        tester.getSemantics(find.byType(SettingsRow)),
        matchesSemantics(label: 'Notifiche\n08:00'),
      );
      handle.dispose();
    });
  });

  group('SettingsRow.toggle with a detail', () {
    const row = 'Notifiche';

    Widget toggle() => SettingsRow.toggle(
      label: row,
      detail: '08:00, 20:00',
      value: false,
      onChanged: (_) {},
    );

    testWidgets('shows it under the label', (tester) async {
      await tester.pumpWidget(_host(toggle()));

      expect(
        tester.getTopLeft(find.text('08:00, 20:00')).dy,
        greaterThan(tester.getTopLeft(find.text(row)).dy),
      );
    });

    testWidgets('reads it together with the label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(toggle()));

      expect(
        tester.getSemantics(find.byType(SettingsRow)).label,
        'Notifiche, 08:00, 20:00',
      );
      handle.dispose();
    });
  });

  testWidgets('every row is at least 44 high', (tester) async {
    await tester.pumpWidget(_host(const SettingsRow.value(label: 'Crediti')));

    expect(
      tester.getSize(find.byType(SettingsRow)).height,
      greaterThanOrEqualTo(44),
    );
  });
}

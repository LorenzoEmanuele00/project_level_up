import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:levelup/ui/organisms/form_header.dart';

import '../../helpers/widget_host.dart';

Widget _header({
  VoidCallback? onCancel,
  VoidCallback? onSave,
  String title = 'Nuova habit',
}) => SizedBox(
  width: 360,
  child: FormHeader(
    cancelLabel: 'Annulla',
    title: title,
    saveLabel: 'Salva',
    onCancel: onCancel ?? () {},
    onSave: onSave,
  ),
);

Size _sizeOfButton(WidgetTester tester, String label) => tester.getSize(
  find.ancestor(of: find.text(label), matching: find.byType(Pressable)).first,
);

void main() {
  testWidgets('shows cancel, title and save', (tester) async {
    await tester.pumpWidget(widgetHost(_header(onSave: () {})));

    expect(find.text('Annulla'), findsOneWidget);
    expect(find.text('Nuova habit'), findsOneWidget);
    expect(find.text('Salva'), findsOneWidget);
  });

  testWidgets('cancel and save call their callbacks', (tester) async {
    var cancels = 0;
    var saves = 0;
    await tester.pumpWidget(
      widgetHost(_header(onCancel: () => cancels++, onSave: () => saves++)),
    );

    await tester.tap(find.text('Annulla'));
    await tester.tap(find.text('Salva'));

    expect(cancels, 1);
    expect(saves, 1);
  });

  testWidgets('save does nothing without a callback', (tester) async {
    var cancels = 0;
    await tester.pumpWidget(widgetHost(_header(onCancel: () => cancels++)));

    await tester.tap(find.text('Salva'));

    expect(find.text('Salva'), findsOneWidget);
    expect(cancels, 0);
  });

  testWidgets('both buttons are at least 44 by 44', (tester) async {
    await tester.pumpWidget(widgetHost(_header(onSave: () {})));

    for (final label in ['Annulla', 'Salva']) {
      final size = _sizeOfButton(tester, label);
      expect(size.width, greaterThan(43.9), reason: label);
      expect(size.height, greaterThan(43.9), reason: label);
    }
  });

  testWidgets('a long title is cut with an ellipsis, not overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        _header(onSave: () {}, title: 'Un titolo molto molto molto lungo'),
        textScale: 2,
      ),
    );

    expect(tester.takeException(), isNull);
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/organisms/sheet_header.dart';

import '../../helpers/widget_host.dart';

void main() {
  testWidgets('shows the title and closes with the chevron', (tester) async {
    var closed = 0;
    await tester.pumpWidget(
      widgetHost(
        SheetHeader(
          title: 'Tutte le habit',
          closeLabel: 'Chiudi',
          onClose: () => closed++,
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Chiudi'));

    expect(find.text('Tutte le habit'), findsOneWidget);
    expect(closed, 1);
  });

  testWidgets('has no action unless one is given', (tester) async {
    await tester.pumpWidget(
      widgetHost(
        SheetHeader(title: 'Titolo', closeLabel: 'Chiudi', onClose: () {}),
      ),
    );

    expect(find.bySemanticsLabel('Nuova'), findsNothing);
  });

  testWidgets('the action shows a plus unless another icon is given', (
    tester,
  ) async {
    Future<void> pump({String? icon}) => tester.pumpWidget(
      widgetHost(
        SheetHeader(
          title: 'Titolo',
          closeLabel: 'Chiudi',
          onClose: () {},
          actionLabel: 'Azione',
          onAction: () {},
          actionIcon: icon ?? 'add',
        ),
      ),
    );
    Finder icon(String name) =>
        find.byWidgetPredicate((w) => w is AppIcon && w.name == name);

    await pump();
    expect(icon('add'), findsOneWidget);

    await pump(icon: 'cog');
    expect(icon('cog'), findsOneWidget);
    expect(icon('add'), findsNothing);
  });

  testWidgets('the action calls onAction', (tester) async {
    var actions = 0;
    await tester.pumpWidget(
      widgetHost(
        SheetHeader(
          title: 'Titolo',
          closeLabel: 'Chiudi',
          onClose: () {},
          actionLabel: 'Nuova',
          onAction: () => actions++,
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Nuova'));

    expect(actions, 1);
  });

  testWidgets('keeps one line unless asked to wrap the title', (tester) async {
    for (final wrap in [false, true]) {
      await tester.pumpWidget(
        widgetHost(
          SizedBox(
            width: 200,
            child: SheetHeader(
              title: 'Un titolo molto lungo',
              closeLabel: 'Chiudi',
              onClose: () {},
              wrapTitle: wrap,
            ),
          ),
        ),
      );

      final title = tester.widget<Text>(find.text('Un titolo molto lungo'));
      expect(title.maxLines, wrap ? isNull : 1);
      expect(title.overflow, wrap ? isNull : TextOverflow.ellipsis);
    }
  });
}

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
}

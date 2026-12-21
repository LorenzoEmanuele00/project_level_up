import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/organisms/confirm_dialog.dart';

import '../../helpers/widget_host.dart';

/// A button that opens the dialog and shows what it returned.
Widget _host({double textScale = 1}) => widgetHost(
  Builder(builder: (context) => _Opener(context: context)),
  textScale: textScale,
);

class _Opener extends StatefulWidget {
  const _Opener({required this.context});

  final BuildContext context;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  String _result = 'none';

  Future<void> _open() async {
    final answer = await showConfirmDialog(
      context,
      title: 'Titolo',
      body: 'Corpo del dialogo',
      keepLabel: 'Tieni',
      confirmLabel: 'Conferma',
    );
    setState(() => _result = '$answer');
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TextButton(onPressed: _open, child: const Text('apri')),
      Text('risultato: $_result'),
    ],
  );
}

void main() {
  testWidgets('shows the title, the body and the two buttons', (tester) async {
    await tester.pumpWidget(_host());

    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();

    expect(find.text('Titolo'), findsOneWidget);
    expect(find.text('Corpo del dialogo'), findsOneWidget);
    expect(find.text('Tieni'), findsOneWidget);
    expect(find.text('Conferma'), findsOneWidget);
  });

  testWidgets('the keep button answers false', (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tieni'));
    await tester.pumpAndSettle();

    expect(find.text('risultato: false'), findsOneWidget);
    expect(find.text('Titolo'), findsNothing);
  });

  testWidgets('the confirm button answers true', (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Conferma'));
    await tester.pumpAndSettle();

    expect(find.text('risultato: true'), findsOneWidget);
  });

  testWidgets('closing it by the barrier answers false', (tester) async {
    await tester.pumpWidget(_host());
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('risultato: false'), findsOneWidget);
  });

  testWidgets('does not overflow with large text', (tester) async {
    await tester.pumpWidget(_host(textScale: 2));
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

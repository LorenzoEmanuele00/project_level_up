import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/state/link_opener.dart';
import 'package:levelup/ui/molecules/linked_text.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

const _text = 'Icons (https://example.com/a-b), license (https://cc.org/4.0/).';

/// The tappable parts of the text on screen.
List<TextSpan> _links(WidgetTester tester) {
  final links = <TextSpan>[];
  tester.widget<RichText>(find.byType(RichText)).text.visitChildren((span) {
    if (span is TextSpan && span.recognizer != null) links.add(span);
    return true;
  });
  return links;
}

Future<void> _pump(WidgetTester tester, LinkOpener open) => tester.pumpWidget(
  ProviderScope(
    overrides: [linkOpenerProvider.overrideWithValue(open)],
    child: widgetHost(const LinkedText(_text, style: TextStyle())),
  ),
);

void main() {
  testWidgets('keeps the text and makes each address a link', (tester) async {
    await _pump(tester, (_) async => true);

    expect(find.text(_text, findRichText: true), findsOneWidget);
    expect(
      [for (final link in _links(tester)) link.text],
      ['https://example.com/a-b', 'https://cc.org/4.0/'],
    );
  });

  testWidgets('a tap opens the address', (tester) async {
    final opened = <Uri>[];
    await _pump(tester, (uri) async {
      opened.add(uri);
      return true;
    });

    (_links(tester).last.recognizer! as TapGestureRecognizer).onTap!();

    expect(opened, [Uri.parse('https://cc.org/4.0/')]);
  });

  testWidgets('a link that does not open is reported', (tester) async {
    for (final LinkOpener failing in [
      (_) async => false,
      (_) async => throw StateError('no browser'),
    ]) {
      final reports = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reports.add;
      await _pump(tester, failing);

      (_links(tester).first.recognizer! as TapGestureRecognizer).onTap!();
      await tester.pump();

      FlutterError.onError = previous;
      expect(reports, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    }
  });
}

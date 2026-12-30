import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/state/link_opener.dart';
import 'package:material_ui/material_ui.dart';

/// A web address, without the punctuation that may close a sentence.
final _address = RegExp(r'https://[^\s()]+[^\s().,;]');

/// [text] with its web addresses underlined and tappable.
class LinkedText extends ConsumerStatefulWidget {
  const LinkedText(this.text, {required this.style, super.key});

  final String text;
  final TextStyle style;

  @override
  ConsumerState<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends ConsumerState<LinkedText> {
  final _recognizers = <String, TapGestureRecognizer>{};

  TapGestureRecognizer _recognizer(String address) => _recognizers.putIfAbsent(
    address,
    () => TapGestureRecognizer()..onTap = () => _open(address),
  );

  Future<void> _open(String address) async {
    try {
      final opened = await ref.read(linkOpenerProvider)(Uri.parse(address));
      if (!opened) _report(StateError('not opened'), StackTrace.current);
    } on Object catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  void _report(Object error, StackTrace stackTrace) => FlutterError.reportError(
    FlutterErrorDetails(
      exception: sanitizedError(error),
      stack: stackTrace,
      library: 'levelup',
      context: ErrorDescription('while opening a link'),
    ),
  );

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var end = 0;
    for (final match in _address.allMatches(widget.text)) {
      final address = match[0]!;
      spans
        ..add(TextSpan(text: widget.text.substring(end, match.start)))
        ..add(
          TextSpan(
            text: address,
            style: const TextStyle(decoration: TextDecoration.underline),
            recognizer: _recognizer(address),
          ),
        );
      end = match.end;
    }
    spans.add(TextSpan(text: widget.text.substring(end)));
    return Text.rich(TextSpan(children: spans), style: widget.style);
  }
}

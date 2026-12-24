import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/organisms/step_scaffold.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _scaffold(int step, {required bool announces}) => widgetHost(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(supportsAnnounce: announces),
      child: StepScaffold(
        step: step,
        stepCount: 5,
        progressLabel: 'Passo $step di 5',
        eyebrow: 'Occhiello',
        title: 'Titolo $step',
        body: 'Testo',
        backLabel: 'Indietro',
        footer: const SizedBox(),
      ),
    ),
  ),
);

Finder get _liveRegion => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.liveRegion == true,
);

void main() {
  testWidgets('announces step and title when the step changes', (tester) async {
    await tester.pumpWidget(_scaffold(1, announces: true));
    expect(tester.takeAnnouncements(), isEmpty);

    await tester.pumpWidget(_scaffold(2, announces: true));
    expect(tester.takeAnnouncements().map((a) => a.message), [
      'Passo 2 di 5. Titolo 2',
    ]);

    await tester.pumpWidget(_scaffold(2, announces: true));
    expect(tester.takeAnnouncements(), isEmpty);

    await tester.pumpWidget(_scaffold(1, announces: true));
    expect(tester.takeAnnouncements().map((a) => a.message), [
      'Passo 1 di 5. Titolo 1',
    ]);
    expect(_liveRegion, findsNothing);
  });

  testWidgets('uses a live region where announcements are not supported', (
    tester,
  ) async {
    await tester.pumpWidget(_scaffold(1, announces: false));
    await tester.pumpWidget(_scaffold(2, announces: false));

    expect(tester.takeAnnouncements(), isEmpty);
    expect(
      tester.widget<Semantics>(_liveRegion).properties.label,
      'Passo 2 di 5. Titolo 2',
    );
  });
}

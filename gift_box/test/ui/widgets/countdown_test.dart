import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../mocks.dart';

void main() {
  const label = 'Open';

  Future<void> pumpCountdown(
    WidgetTester tester,
    CountdownState state, {
    VoidCallback? onPressed,
  }) {
    final cubit = MockCountdownCubit();
    whenListen(
      cubit,
      const Stream<CountdownState>.empty(),
      initialState: state,
    );

    return tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<CountdownCubit>.value(
          value: cubit,
          child: Center(
            child: Countdown(label: label, onPressed: onPressed ?? () {}),
          ),
        ),
      ),
    );
  }

  testWidgets('shows nothing before the first remaining time.', (tester) async {
    await pumpCountdown(tester, const CountdownLoadInProgress());

    expect(find.byType(Text), findsNothing);
  });

  testWidgets('shows the remaining time.', (tester) async {
    await pumpCountdown(
      tester,
      const CountdownRunning(
        Duration(days: 1, hours: 2, minutes: 3, seconds: 4),
      ),
    );

    expect(find.text('01:02:03:04'), findsOneWidget);
  });

  testWidgets(
    'keeps a long countdown on one line inside a small screen.',
    (tester) async {
      const screen = Size(320, 640);
      const digits = '1000:00:00:00';
      tester.view
        ..physicalSize = screen
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpCountdown(tester, const CountdownRunning(Duration(days: 1000)));

      final lines = tester
          .renderObject<RenderParagraph>(find.text(digits))
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: digits.length),
          );
      expect(lines, hasLength(1));
      final Rect(:left, :right) = tester.getRect(find.text(digits));
      expect(left, greaterThanOrEqualTo(0));
      expect(right, lessThanOrEqualTo(screen.width));
    },
  );

  testWidgets('calls onPressed for the button once the time is up.', (
    tester,
  ) async {
    var presses = 0;
    await pumpCountdown(
      tester,
      const CountdownFinished(),
      onPressed: () => presses++,
    );

    await tester.tap(find.widgetWithText(FilledButton, label));

    expect(presses, 1);
  });
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/widgets/countdown/countdown.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

String _getText(WidgetTester tester) =>
    tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).join();

void main() {
  final button = find.byType(FilledButton);
  late StreamController<CountdownState> states;
  setUp(() => states = StreamController<CountdownState>());
  tearDown(() => states.close());

  Future<void> pumpCountdown(
    WidgetTester tester,
    CountdownState state, {
    VoidCallback? onPressed,
  }) {
    final cubit = MockCountdownCubit();
    whenListen(
      cubit,
      states.stream,
      initialState: state,
    );

    return tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<CountdownCubit>.value(
          value: cubit,
          child: Center(
            child: Countdown(
              colors: const (
                background: Colors.indigo,
                foreground: Colors.amber,
              ),
              labels: countdownLabels,
              onPressed: onPressed ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows nothing before the first remaining time.', (tester) async {
    await pumpCountdown(tester, const CountdownLoadInProgress());

    expect(find.byType(Text), findsNothing);
  });

  for (final (remainingTime, text) in const [
    (Duration(days: 12, hours: 7, minutes: 42, seconds: 18), '12days07:42:18'),
    (Duration(days: 1), '1day00:00:00'),
    (Duration(hours: 23, minutes: 59, seconds: 59), '23:59:59'),
    (Duration(minutes: 59, seconds: 59), '59:59'),
  ]) {
    testWidgets('shows $remainingTime as $text.', (tester) async {
      await pumpCountdown(tester, CountdownRunning(remainingTime));
      expect(_getText(tester), text);
    });
  }

  testWidgets('aligns the day count and unit on their baseline.', (
    tester,
  ) async {
    await pumpCountdown(tester, const CountdownRunning(Duration(days: 12)));

    double baseline(String text) {
      final box = tester.renderObject<RenderBox>(find.text(text));
      final distance = box.getDryBaseline(box.constraints, .alphabetic)!;
      return box.localToGlobal(Offset(0, distance)).dy;
    }

    expect(baseline('days'), closeTo(baseline('2'), 0.01));
  });

  testWidgets('reads out the remaining time once and without seconds.', (
    tester,
  ) async {
    await pumpCountdown(
      tester,
      const CountdownRunning(
        Duration(days: 12, hours: 7, minutes: 42, seconds: 18),
      ),
    );
    expect(
      tester.getSemantics(button),
      matchesSemantics(label: '12 days, 7 hours, 42 minutes'),
    );
  });

  testWidgets('moves only the digits that change.', (tester) async {
    await pumpCountdown(
      tester,
      const CountdownRunning(Duration(minutes: 42, seconds: 18)),
    );
    states.add(const CountdownRunning(Duration(minutes: 42, seconds: 17)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Only the last digit overlaps as the 8 slides out and the 7 slides in.
    expect(_getText(tester), '42:187');
    await tester.pumpAndSettle();
    expect(_getText(tester), '42:17');
  });

  testWidgets('uses the photo foreground for every part of the time.', (
    tester,
  ) async {
    await pumpCountdown(tester, const CountdownRunning(Duration(days: 1)));
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      expect(
        text.text.style?.color,
        Colors.amber,
      );
    }
  });

  for (final state in const [
    CountdownRunning(Duration(days: 1000)),
    CountdownFinished(),
  ]) {
    testWidgets('fits $state on a small screen with large text.', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpCountdown(tester, state);
      expect(tester.getTopLeft(button).dx, greaterThanOrEqualTo(0));
      expect(tester.getTopRight(button).dx, lessThanOrEqualTo(320));
    });
  }

  testWidgets('grows into a button once the time is up.', (tester) async {
    var presses = 0;
    await pumpCountdown(
      tester,
      const CountdownRunning(Duration(seconds: 1)),
      onPressed: () => presses++,
    );
    expect(tester.getSize(button).height, 80);
    await tester.tapAt(tester.getCenter(button));
    expect(presses, 0);
    states.add(const CountdownFinished());
    await tester.pumpAndSettle();
    expect(tester.getSize(button).height, 96);
    await tester.tap(find.text('Open gift'));
    expect(presses, 1);
  });

  testWidgets('squares off while pressed.', (tester) async {
    await pumpCountdown(tester, const CountdownFinished());
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pumpAndSettle();
    final material = tester.widget<Material>(
      find.descendant(of: button, matching: find.byType(Material)),
    );
    expect(
      (material.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(16),
    );
    await gesture.up();
  });
}

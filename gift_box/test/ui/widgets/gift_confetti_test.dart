import 'package:confetti/confetti.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpConfetti(
    WidgetTester tester, {
    required bool disableAnimations,
  }) => tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: const GiftConfetti(child: Text('gift')),
      ),
    ),
  );

  ConfettiControllerState confettiState(WidgetTester tester) => tester
      .widget<ConfettiWidget>(find.byType(ConfettiWidget))
      .confettiController
      .state;

  testWidgets('plays confetti around the child.', (tester) async {
    await pumpConfetti(tester, disableAnimations: false);

    expect(confettiState(tester), ConfettiControllerState.playing);
    expect(find.text('gift'), findsOneWidget);
  });

  testWidgets('plays only while animations are turned on.', (tester) async {
    await pumpConfetti(tester, disableAnimations: true);
    expect(confettiState(tester), ConfettiControllerState.stopped);
    expect(find.text('gift'), findsOneWidget);

    await pumpConfetti(tester, disableAnimations: false);
    expect(confettiState(tester), ConfettiControllerState.playing);

    await pumpConfetti(tester, disableAnimations: true);
    expect(confettiState(tester), ConfettiControllerState.stopped);
  });
}

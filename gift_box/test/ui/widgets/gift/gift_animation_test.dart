import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/widgets/gift/gift_animation.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rive/rive.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  late MockStateMachine stateMachine;
  late _FakeBooleanInput rightKey;
  late _FakeBooleanInput wrongKey;
  late _FakeBooleanInput lock;
  late _FakeNumberInput skin;
  late int stuckKeys;

  setUpAll(() {
    keepAssetsLoading();
    registerFallbackValue((Event _) {});
  });

  setUp(() {
    stateMachine = MockStateMachine();
    rightKey = _FakeBooleanInput();
    wrongKey = _FakeBooleanInput();
    lock = _FakeBooleanInput();
    skin = _FakeNumberInput();
    stuckKeys = 0;
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    when(() => stateMachine.boolean('Is key correct')).thenReturn(rightKey);
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    when(() => stateMachine.boolean('Is key wrong')).thenReturn(wrongKey);
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    when(() => stateMachine.boolean('Is lock falling')).thenReturn(lock);
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    when(() => stateMachine.number('Skin number')).thenReturn(skin);
  });

  Future<void> pumpGift(
    WidgetTester tester, {
    bool isOpen = false,
    int wrongKeys = 0,
    VoidCallback? onLoaded,
    VoidCallback? onOpened,
  }) => tester.pumpWidget(
    MaterialApp(
      home: GiftAnimation(
        skin: .purple,
        isOpen: isOpen,
        wrongKeys: wrongKeys,
        onLoaded: onLoaded ?? () {},
        onKeyStuck: () => stuckKeys++,
        onOpened: onOpened ?? () {},
      ),
    ),
  );

  void finishLoading(WidgetTester tester) =>
      tester.widget<RivePlayer>(find.byType(RivePlayer)).onLoaded!(
        stateMachine,
      );

  void failLoading(WidgetTester tester) {
    // RiveWidgetBuilder rebuilds right before, which asks for a frame.
    tester.binding.scheduleFrame();
    tester.widget<RivePlayer>(find.byType(RivePlayer)).onFailed!();
  }

  Future<OnRiveEvent> pumpLoadedGift(WidgetTester tester) async {
    await pumpGift(tester);
    finishLoading(tester);
    await tester.pump();
    return verify(() => stateMachine.addEventListener(captureAny()))
            .captured
            .single
        as OnRiveEvent;
  }

  // The file fires both events when a key enters or leaves the lock, then
  // resets both inputs before Dart microtasks run.
  Future<void> keyEvent(WidgetTester tester, OnRiveEvent listener) {
    listener(_event('Key wrong event'));
    listener(_event('Key correct event'));
    wrongKey.value = false;
    rightKey.value = false;
    return tester.pump();
  }

  testWidgets('tells when the gift has loaded.', (tester) async {
    var calls = 0;
    await pumpGift(tester, onLoaded: () => calls++);
    expect(calls, 0);

    finishLoading(tester);
    expect(calls, 1);
  });

  testWidgets('does not tell that the gift has loaded when Rive fails.', (
    tester,
  ) async {
    var calls = 0;
    await pumpGift(tester, onLoaded: () => calls++);
    failLoading(tester);
    await tester.pumpAndSettle();

    expect(calls, 0);
  });

  testWidgets('shows the closed gift in the given skin.', (tester) async {
    await pumpGift(tester);
    finishLoading(tester);
    await tester.pump();

    expect(skin.value, 2);
    expect(rightKey.value, isFalse);
    expect(wrongKey.value, isFalse);
  });

  testWidgets('keeps taps away from Rive, which would shake the lock.', (
    tester,
  ) async {
    await pumpGift(tester);

    expect(
      find.descendant(
        of: find.byType(GiftAnimation),
        matching: find.byType(IgnorePointer),
      ),
      findsOneWidget,
    );
  });

  for (final (screen, width) in const [('phone', 320.0), ('tablet', 1000.0)]) {
    testWidgets('leaves room for the open lid on a $screen.', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 400);
      addTearDown(tester.view.reset);
      await pumpGift(tester);

      final player = tester.widget<RivePlayer>(find.byType(RivePlayer));
      final surface = tester.getRect(find.byType(RivePlayer));
      final artboard = AABB.fromLTWH(0, 0, 412, 319);
      final gift = artboard.transform(
        Renderer.computeAlignment(
          RiveDefaults.fit,
          player.alignment,
          AABB.fromLTRB(
            surface.left,
            surface.top,
            surface.right,
            surface.bottom,
          ),
          artboard,
          1,
        ),
      );

      expect(gift.top, closeTo(0, 0.01));
      expect(gift.bottom, closeTo(400, 0.01));
      expect(gift.center().x, closeTo(width / 2, 0.01));
      // The lid rises 3.6 % of the height above the artboard.
      expect(surface.top, lessThan(-0.036 * 400));
    });
  }

  testWidgets('plays a wrong key received while loading.', (tester) async {
    await pumpGift(tester);
    await pumpGift(tester, wrongKeys: 1);
    finishLoading(tester);
    await tester.pump();

    expect(wrongKey.value, isTrue);
  });

  testWidgets('restores the lock after Rive resets it.', (tester) async {
    final onRiveEvent = await pumpLoadedGift(tester);
    expect(lock.value, isTrue);

    // Rive resets the input after dispatching the event.
    onRiveEvent(_event('Fall lock event'));
    lock.value = false;
    await tester.pump();

    expect(lock.value, isTrue);
  });

  testWidgets('waits for the right key when Rive fails.', (tester) async {
    var calls = 0;
    void onOpened() => calls++;
    await pumpGift(tester, onOpened: onOpened);
    failLoading(tester);
    await tester.pump();
    expect(calls, 0);

    await pumpGift(tester, isOpen: true, onOpened: onOpened);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('calls onOpened when Rive fails after the right key.', (
    tester,
  ) async {
    var calls = 0;
    await pumpGift(tester, isOpen: true, onOpened: () => calls++);
    failLoading(tester);
    await tester.pumpAndSettle();

    expect(calls, 1);
  });

  testWidgets('opens the gift for the right key.', (tester) async {
    await pumpGift(tester);
    finishLoading(tester);

    await pumpGift(tester, isOpen: true);
    await tester.pump();

    expect(rightKey.value, isTrue);
  });

  testWidgets('opens the gift after loading if the key was faster.', (
    tester,
  ) async {
    await pumpGift(tester);
    await pumpGift(tester, isOpen: true);

    finishLoading(tester);
    await tester.pump();

    expect(rightKey.value, isTrue);
  });

  testWidgets('reports a wrong key once, even if another arrives on the way.', (
    tester,
  ) async {
    final listener = await pumpLoadedGift(tester);
    await pumpGift(tester, wrongKeys: 1);
    expect(wrongKey.value, isTrue);
    await pumpGift(tester, wrongKeys: 2);
    expect(stuckKeys, 0);

    await keyEvent(tester, listener); // The key gets stuck.
    expect(stuckKeys, 1);
    expect(wrongKey.value, isFalse);

    await keyEvent(tester, listener); // The key leaves.
    expect(stuckKeys, 1);
    expect(wrongKey.value, isFalse);
  });

  testWidgets('keeps a second wrong key when the first one leaves.', (
    tester,
  ) async {
    final listener = await pumpLoadedGift(tester);
    await pumpGift(tester, wrongKeys: 1);
    await keyEvent(tester, listener);
    await pumpGift(tester, wrongKeys: 2);

    await keyEvent(tester, listener);
    expect(stuckKeys, 1);
    expect(wrongKey.value, isTrue);

    await keyEvent(tester, listener);
    expect(stuckKeys, 2);
    expect(wrongKey.value, isFalse);
  });

  testWidgets('keeps the right key through a failed attempt.', (tester) async {
    var opened = false;
    final listener = await pumpLoadedGift(tester);
    await pumpGift(tester, wrongKeys: 1);
    await pumpGift(tester, isOpen: true, onOpened: () => opened = true);

    await keyEvent(tester, listener); // The wrong key gets stuck.
    expect(rightKey.value, isTrue);
    await keyEvent(tester, listener); // The wrong key leaves.
    expect(rightKey.value, isTrue);
    await keyEvent(tester, listener); // The right key arrives.
    expect(stuckKeys, 1);
    expect(opened, isFalse);

    listener(_event('Animation end event'));
    expect(opened, isTrue);
  });

  testWidgets('reports wrong keys although Rive fails.', (tester) async {
    await pumpGift(tester);
    await pumpGift(tester, wrongKeys: 1);
    failLoading(tester);
    await tester.pumpAndSettle();
    expect(stuckKeys, 1);

    await pumpGift(tester, wrongKeys: 2);
    await tester.pumpAndSettle();
    expect(stuckKeys, 2);
  });

  testWidgets('reports the opening only once, when the lid is up.', (
    tester,
  ) async {
    var calls = 0;
    void onOpened() => calls++;
    final listener = await pumpLoadedGift(tester);
    await pumpGift(tester, isOpen: true, onOpened: onOpened);

    await keyEvent(tester, listener);
    expect(stuckKeys, 0);
    expect(calls, 0);

    listener(_event('Animation end event'));
    expect(calls, 1);
    await pumpGift(tester, isOpen: true, onOpened: onOpened);
    listener(_event('Animation end event'));
    expect(calls, 1);
  });

  testWidgets('releases the Rive inputs when it is removed.', (tester) async {
    await pumpGift(tester);
    finishLoading(tester);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(rightKey.isDisposed, isTrue);
    expect(wrongKey.isDisposed, isTrue);
    expect(lock.isDisposed, isTrue);
    expect(skin.isDisposed, isTrue);
  });
}

Event _event(String name) {
  final event = MockGeneralEvent();
  when(() => event.name).thenReturn(name);

  return event;
}

final class _FakeBooleanInput() extends Fake implements BooleanInput {
  @override
  bool value = false;

  bool isDisposed = false;

  @override
  void dispose() => isDisposed = true;
}

final class _FakeNumberInput() extends Fake implements NumberInput {
  @override
  double value = 0;

  bool isDisposed = false;

  @override
  void dispose() => isDisposed = true;
}

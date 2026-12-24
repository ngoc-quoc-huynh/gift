import 'package:flutter_test/flutter_test.dart';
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
  late _FakeNumberInput skin;

  setUpAll(() {
    keepAssetsLoading();
    registerFallbackValue((Event _) {});
  });

  setUp(() {
    stateMachine = MockStateMachine();
    rightKey = _FakeBooleanInput();
    wrongKey = _FakeBooleanInput();
    skin = _FakeNumberInput();
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    when(() => stateMachine.boolean('Is key correct')).thenReturn(rightKey);
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    when(() => stateMachine.boolean('Is key wrong')).thenReturn(wrongKey);
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    when(() => stateMachine.number('Skin number')).thenReturn(skin);
  });

  Future<void> pumpGift(
    WidgetTester tester, {
    bool isOpen = false,
    int wrongKeys = 0,
    VoidCallback? onOpened,
  }) => tester.pumpWidget(
    MaterialApp(
      home: GiftAnimation(
        skin: .purple,
        isOpen: isOpen,
        wrongKeys: wrongKeys,
        onOpened: onOpened,
      ),
    ),
  );

  void finishLoading(WidgetTester tester) =>
      tester.widget<RivePlayer>(find.byType(RivePlayer)).onLoaded!(
        stateMachine,
      );

  void failLoading(WidgetTester tester) =>
      tester.widget<RivePlayer>(find.byType(RivePlayer)).onFailed!();

  /// The listener for the events of the Rive animation.
  OnRiveEvent findRiveListener() =>
      verify(() => stateMachine.addEventListener(captureAny())).captured.single
          as OnRiveEvent;

  testWidgets('shows the closed gift in the given skin.', (tester) async {
    await pumpGift(tester);
    finishLoading(tester);
    await tester.pump();

    expect(skin.value, 2);
    expect(rightKey.value, isFalse);
    expect(wrongKey.value, isFalse);
  });

  testWidgets('opens when already unlocked at first build.', (tester) async {
    await pumpGift(tester, isOpen: true);
    finishLoading(tester);
    await tester.pump();

    expect(rightKey.value, isTrue);
  });

  testWidgets('plays a wrong key received while loading.', (tester) async {
    await pumpGift(tester);
    await pumpGift(tester, wrongKeys: 1);
    finishLoading(tester);

    expect(wrongKey.value, isTrue);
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

  testWidgets('opens the gift although a failed attempt releases the key.', (
    tester,
  ) async {
    await pumpGift(tester);
    finishLoading(tester);
    await pumpGift(tester, wrongKeys: 1);
    await pumpGift(tester, isOpen: true);
    await tester.pump();

    rightKey.value = false;
    await tester.pump(const Duration(seconds: 2));

    expect(rightKey.value, isTrue);
  });

  testWidgets('plays the failed attempt for every wrong key.', (tester) async {
    await pumpGift(tester);
    finishLoading(tester);

    for (final (wrongKeys, isPlayed) in const [
      (1, true),
      (1, false),
      (2, true),
      (0, false),
    ]) {
      wrongKey.value = false;
      await pumpGift(tester, wrongKeys: wrongKeys);

      expect(wrongKey.value, isPlayed, reason: '$wrongKeys wrong keys');
    }
  });

  testWidgets('calls onOpened when the opening animation has ended.', (
    tester,
  ) async {
    var calls = 0;
    await pumpGift(tester);
    finishLoading(tester);
    await pumpGift(tester, isOpen: true, onOpened: () => calls++);
    final onRiveEvent = findRiveListener();

    onRiveEvent(_event('Key correct event'));
    expect(calls, 0);

    onRiveEvent(_event('Animation end event'));
    expect(calls, 1);
  });

  testWidgets('does not open again on a rebuild.', (tester) async {
    await pumpGift(tester);
    finishLoading(tester);
    await pumpGift(tester, isOpen: true);
    findRiveListener()(_event('Animation end event'));

    rightKey.value = false;
    await pumpGift(tester, isOpen: true);
    await tester.pumpAndSettle();

    expect(rightKey.value, isFalse);
  });

  testWidgets('releases the Rive inputs when it is removed.', (tester) async {
    await pumpGift(tester);
    finishLoading(tester);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(rightKey.isDisposed, isTrue);
    expect(wrongKey.isDisposed, isTrue);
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

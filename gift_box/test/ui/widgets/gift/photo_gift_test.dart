import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/widgets/gift/gift_animation.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  const errorNotification = 'HapticFeedbackType.errorNotification';
  const successNotification = 'HapticFeedbackType.successNotification';
  const longLabels = GiftLabels(
    holdKey: 'Halte den Schluessel ans Handy',
    wrongKey: 'Falscher Schluessel, noch einmal',
    turnOnNfc: 'NFC einschalten',
    nfcSettingsFailed: 'Suche in den Einstellungen nach NFC.',
    opened: 'Dein Geschenk ist offen!',
    stopped:
        'Zu viele falsche Schluessel. Starte die App neu, um es erneut '
        'zu versuchen.',
  );
  final gift = find.byType(GiftAnimation);
  final nfcStatus = MockNfcStatusCubit();
  final vibrations = <Object?>[];

  void setNfcStatus(
    NfcStatusState state, [
    Stream<NfcStatusState> states = const Stream.empty(),
  ]) => whenListen(nfcStatus, states, initialState: state);

  setUpAll(
    () async => serveAssets({
      'white.webp': await createImage(Colors.white),
      'orange.webp': await createImage(Colors.orange),
      'black.webp': await createImage(Colors.black),
    }),
  );

  setUp(() {
    vibrations.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            vibrations.add(call.arguments);
          }
          return null;
        });
    setNfcStatus(const NfcStatusLoadOnSuccess(isEnabled: true));
    when(nfcStatus.check).thenAnswer((_) => Future<void>.value());
    when(nfcStatus.openSettings).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    reset(nfcStatus);
  });

  void setScreen(WidgetTester tester, Size size) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = const FakeViewPadding(top: 24, bottom: 48);
    addTearDown(tester.view.reset);
  }

  Future<void> pumpGift(
    WidgetTester tester, {
    String photo = 'photo.webp',
    bool isOpen = false,
    int wrongKeys = 0,
    bool isStopped = false,
    GiftLabels labels = giftLabels,
    VoidCallback? onOpened,
  }) => tester.pumpWidget(
    BlocProvider<NfcStatusCubit>.value(
      value: nfcStatus,
      child: MaterialApp(
        home: Scaffold(
          body: PhotoGift(
            photo: photo,
            skin: .red,
            isOpen: isOpen,
            wrongKeys: wrongKeys,
            isStopped: isStopped,
            labels: labels,
            onOpened: onOpened,
          ),
        ),
      ),
    ),
  );

  GiftAnimation animation(WidgetTester tester) =>
      tester.widget<GiftAnimation>(find.byType(GiftAnimation));

  /// Lets the gift load, which the assets never do here, and grow.
  Future<void> growGift(WidgetTester tester) async {
    animation(tester).onLoaded();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpGrownGift(WidgetTester tester) async {
    setScreen(tester, const Size(412, 915));
    await pumpGift(tester);
    await growGift(tester);
  }

  double opacityOf(Element text) {
    var result = 1.0;
    text.visitAncestorElements((ancestor) {
      result *= switch (ancestor.widget) {
        Opacity(:final opacity) => opacity,
        FadeTransition(:final opacity) => opacity.value,
        _ => 1,
      };
      return true;
    });
    return result;
  }

  List<String?> visibleTexts() => [
    for (final element in find.byType(Text).evaluate())
      if (opacityOf(element) > 0) (element.widget as Text).data,
  ];

  Matcher spans(double top, double bottom) => isA<Rect>()
      .having((rect) => rect.top, 'top', closeTo(top, 0.5))
      .having((rect) => rect.bottom, 'bottom', closeTo(bottom, 0.5));

  for (final (situation, text, act)
      in <(String, String?, Future<void> Function(WidgetTester tester))>[
        (
          'while it waits for a key',
          giftLabels.holdKey,
          (_) => Future<void>.value(),
        ),
        (
          'while a wrong key is on its way',
          null,
          (tester) => pumpGift(tester, wrongKeys: 1),
        ),
        (
          'once a wrong key is stuck',
          giftLabels.wrongKey,
          (tester) async {
            await pumpGift(tester, wrongKeys: 1);
            animation(tester).onKeyStuck();
          },
        ),
        (
          'while the next wrong key is on its way',
          null,
          (tester) async {
            await pumpGift(tester, wrongKeys: 1);
            animation(tester).onKeyStuck();
            await pumpGift(tester, wrongKeys: 2);
          },
        ),
        (
          'after the right key',
          null,
          (tester) => pumpGift(tester, isOpen: true),
        ),
        (
          'after the right key that follows a stuck one',
          null,
          (tester) async {
            await pumpGift(tester, wrongKeys: 1);
            animation(tester).onKeyStuck();
            await pumpGift(tester, wrongKeys: 1, isOpen: true);
          },
        ),
        (
          'when NFC stops',
          giftLabels.stopped,
          (tester) => pumpGift(tester, isStopped: true),
        ),
        (
          'when NFC stops with a wrong key on its way',
          giftLabels.stopped,
          (tester) async {
            await pumpGift(tester, wrongKeys: 1);
            await pumpGift(tester, wrongKeys: 1, isStopped: true);
          },
        ),
      ]) {
    testWidgets('shows ${text == null ? 'no text' : '"$text"'} $situation.', (
      tester,
    ) async {
      await pumpGrownGift(tester);

      await act(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(visibleTexts(), [?text]);
    });
  }

  testWidgets('has white status bar icons.', (tester) async {
    await pumpGrownGift(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('gives the gift a head start before the first text.', (
    tester,
  ) async {
    setScreen(tester, const Size(412, 915));
    await pumpGift(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(visibleTexts(), isEmpty);

    await tester.pump(const Duration(milliseconds: 380));
    final text = tester.element(find.text(giftLabels.holdKey));
    expect(opacityOf(text), 1);
  });

  for (final photo in const ['white.webp', 'black.webp']) {
    testWidgets('keeps the text readable on $photo.', (tester) async {
      final images = find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image != null,
      );
      setScreen(tester, const Size(412, 915));
      await pumpGift(tester, photo: photo);
      await pumpUntil(
        tester,
        '$photo and its soft copy',
        () => images.evaluate().length == 2,
      );
      await tester.pump(const Duration(seconds: 1));

      await expectLater(
        tester,
        meetsGuideline(
          CustomMinimumContrastGuideline(
            finder: find.text(giftLabels.holdKey),
            // The WCAG minimum for large text.
            minimumRatio: 3,
          ),
        ),
      );
    });
  }

  testWidgets('vibrates when a key is read and for its result.', (
    tester,
  ) async {
    await pumpGrownGift(tester);
    expect(vibrations, isEmpty);

    await pumpGift(tester, wrongKeys: 1);
    expect(vibrations, [null]);

    animation(tester).onKeyStuck();
    expect(vibrations, [null, errorNotification]);

    await pumpGift(tester, isOpen: true);
    expect(vibrations, [null, errorNotification, null]);

    animation(tester).onOpened();
    expect(vibrations, [null, errorNotification, null, successNotification]);
  });

  testWidgets(
    'does not vibrate for a wrong key that gets stuck after the right one.',
    (tester) async {
      await pumpGrownGift(tester);
      await pumpGift(tester, wrongKeys: 1);
      await pumpGift(tester, wrongKeys: 1, isOpen: true);

      animation(tester).onKeyStuck();

      expect(vibrations, [null, null]);
    },
  );

  testWidgets('vibrates once when NFC stops.', (tester) async {
    await pumpGrownGift(tester);
    await pumpGift(tester, wrongKeys: 1);
    await pumpGift(tester, isStopped: true);
    expect(vibrations, [null, errorNotification]);

    await pumpGift(tester, isStopped: true);
    animation(tester).onKeyStuck();

    expect(vibrations, [null, errorNotification]);
  });

  testWidgets('shows the opened message when the gift fails to load.', (
    tester,
  ) async {
    await pumpGift(tester, isOpen: true);
    tester.widget<RivePlayer>(find.byType(RivePlayer)).onFailed!();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(visibleTexts(), [giftLabels.opened]);
  });

  testWidgets('moves on one second after the lid is up.', (tester) async {
    var calls = 0;
    await pumpGrownGift(tester);
    await pumpGift(tester, isOpen: true, onOpened: () => calls++);

    animation(tester).onOpened();
    await tester.pump(const Duration(milliseconds: 999));
    expect(calls, 0);

    await tester.pump(const Duration(milliseconds: 1));
    expect(calls, 1);
  });

  testWidgets('does not move on after it was left.', (tester) async {
    var calls = 0;
    await pumpGrownGift(tester);
    await pumpGift(tester, isOpen: true, onOpened: () => calls++);

    animation(tester).onOpened();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));

    expect(calls, 0);
  });

  testWidgets('keeps the gift in place when the text changes.', (tester) async {
    await pumpGrownGift(tester);
    final initial = tester.getRect(gift);

    await pumpGift(tester, wrongKeys: 1);
    animation(tester).onKeyStuck();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(gift), initial);

    await pumpGift(tester, isStopped: true);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(gift), initial);
  });

  testWidgets('offers to turn on NFC only while it is off.', (tester) async {
    final states = StreamController<NfcStatusState>();
    // Waiting for it would hang after a failure.
    addTearDown(() => unawaited(states.close()));
    setNfcStatus(const NfcStatusLoadInProgress(), states.stream);
    await pumpGrownGift(tester);
    expect(visibleTexts(), [giftLabels.holdKey]);
    final initial = tester.getRect(gift);

    for (final (state, isOffered) in const [
      (NfcStatusLoadOnFailure(), false),
      (NfcStatusLoadOnSuccess(isEnabled: false), true),
      (NfcStatusLoadOnSuccess(isEnabled: true), false),
    ]) {
      states.add(state);
      await tester.pumpAndSettle();

      expect(visibleTexts(), [
        giftLabels.holdKey,
        if (isOffered) giftLabels.turnOnNfc,
      ]);
      expect(tester.getRect(gift), initial);
    }
  });

  testWidgets('keeps the photo colors when the button goes.', (tester) async {
    final button = find.byType(FilledButton);
    final states = StreamController<NfcStatusState>();
    addTearDown(() => unawaited(states.close()));
    setNfcStatus(
      const NfcStatusLoadOnSuccess(isEnabled: false),
      states.stream,
    );
    await pumpGift(tester, photo: 'orange.webp');
    final orange = muted(Colors.orange);
    await pumpUntil(
      tester,
      'the orange photo colors',
      () => buttonColors(tester, button) == orange,
    );

    states.add(const NfcStatusLoadOnSuccess(isEnabled: true));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(button).enabled, isFalse);
    expect(buttonColors(tester, button), orange);
  });

  testWidgets('explains how to enable NFC when settings cannot open.', (
    tester,
  ) async {
    final states = StreamController<NfcStatusState>();
    addTearDown(() => unawaited(states.close()));
    const off = NfcStatusLoadOnSuccess(isEnabled: false);
    setNfcStatus(off, states.stream);
    await pumpGrownGift(tester);

    states
      ..add(const NfcSettingsOpenOnFailure())
      ..add(off);
    await tester.pumpAndSettle();

    expect(find.text(giftLabels.nfcSettingsFailed), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
      isTrue,
    );
  });

  testWidgets('opens the NFC settings.', (tester) async {
    setNfcStatus(const NfcStatusLoadOnSuccess(isEnabled: false));
    setScreen(tester, const Size(412, 915));
    // The hidden "stopped" text is long enough to cover the button.
    await pumpGift(tester, labels: longLabels);
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text(longLabels.turnOnNfc));

    verify(nfcStatus.openSettings).called(1);
  });

  for (final (reason, isOpen, isStopped) in const [
    ('the right key was read', true, false),
    ('NFC has stopped', false, true),
  ]) {
    testWidgets('hides the button when $reason.', (tester) async {
      setNfcStatus(const NfcStatusLoadOnSuccess(isEnabled: false));
      await pumpGrownGift(tester);
      expect(visibleTexts(), contains(giftLabels.turnOnNfc));

      await pumpGift(tester, isOpen: isOpen, isStopped: isStopped);
      await tester.pump(const Duration(seconds: 1));
      expect(visibleTexts(), isNot(contains(giftLabels.turnOnNfc)));

      await tester.tap(find.text(giftLabels.turnOnNfc), warnIfMissed: false);
      verifyNever(nfcStatus.openSettings);
    });
  }

  testWidgets('checks NFC again when the app is back in front.', (
    tester,
  ) async {
    await pumpGrownGift(tester);
    verifyNever(nfcStatus.check);

    tester.binding
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.resumed);

    verify(nfcStatus.check).called(1);
  });

  testWidgets('grows out of the button once the gift has loaded.', (
    tester,
  ) async {
    setScreen(tester, const Size(412, 915));
    await pumpGift(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(gift), spans(741.3, 786.6));

    animation(tester).onLoaded();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    expect(tester.getRect(gift), spans(257.8, 711));
  });

  for (final (nfc, isEnabled) in const [('on', true), ('off', false)]) {
    testWidgets('fits the largest font on a small phone, NFC $nfc.', (
      tester,
    ) async {
      const screen = Size(320, 640);
      setNfcStatus(NfcStatusLoadOnSuccess(isEnabled: isEnabled));
      setScreen(tester, screen);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpGift(tester, labels: longLabels);
      await growGift(tester);

      for (final text in [
        longLabels.holdKey,
        longLabels.wrongKey,
        longLabels.turnOnNfc,
        longLabels.stopped,
      ]) {
        final area = Offset.zero & screen;
        expect(area.expandToInclude(tester.getRect(find.text(text))), area);
      }
      expect(
        tester.getSize(gift).height,
        greaterThanOrEqualTo(screen.height / 4),
      );
      if (!isEnabled) {
        final target = tester.getRect(find.byType(FilledButton));
        expect(target.height, greaterThanOrEqualTo(48));
        expect(target.width, greaterThanOrEqualTo(48));
      }
    });
  }

  testWidgets('grows to at most 640 dp on a tablet.', (tester) async {
    setScreen(tester, const Size(800, 1280));
    await pumpGift(tester);
    await growGift(tester);

    expect(tester.getSize(gift).height, 640);
  });

  testWidgets(
    'shortens the gift entrance and text fade with reduced motion.',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      setScreen(tester, const Size(412, 915));
      await pumpGift(tester);

      animation(tester).onLoaded();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));

      expect(tester.getRect(gift), spans(257.8, 711));
      expect(opacityOf(tester.element(find.text(giftLabels.holdKey))), 1);
    },
  );

  testWidgets('reads out each text once.', (tester) async {
    await pumpGrownGift(tester);
    expect(tester.semantics.simulatedAccessibilityTraversal(), [
      isSemantics(label: giftLabels.holdKey, isLiveRegion: true),
    ]);

    await pumpGift(tester, isOpen: true);
    animation(tester).onOpened();
    await tester.pump();
    expect(tester.semantics.simulatedAccessibilityTraversal(), [
      isSemantics(label: giftLabels.opened, isLiveRegion: true),
    ]);
  });

  testWidgets('announces the button.', (tester) async {
    setNfcStatus(const NfcStatusLoadOnSuccess(isEnabled: false));
    await pumpGrownGift(tester);

    expect(tester.semantics.simulatedAccessibilityTraversal(), [
      isSemantics(label: giftLabels.holdKey, isLiveRegion: true),
      isSemantics(
        label: giftLabels.turnOnNfc,
        isButton: true,
        isLiveRegion: true,
      ),
    ]);
  });
}

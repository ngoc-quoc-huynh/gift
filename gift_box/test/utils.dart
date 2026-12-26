import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';

final countdownLabels = CountdownLabels(
  openGift: 'Open gift',
  lessThanAMinute: 'Less than a minute',
  days: (count) => count == 1 ? 'day' : 'days',
  hours: (count) => count == 1 ? 'hour' : 'hours',
  minutes: (count) => count == 1 ? 'minute' : 'minutes',
);

const giftLabels = GiftLabels(
  holdKey: 'Hold your key',
  wrongKey: 'Wrong key',
  turnOnNfc: 'Turn on NFC',
  nfcSettingsFailed: 'Search for NFC in Settings.',
  opened: 'Gift is open',
  stopped: 'NFC stopped',
);

/// Keeps every asset loading: Rive files need native code, which is missing in
/// tests, and test photos do not exist.
void keepAssetsLoading() => TestWidgetsFlutterBinding.ensureInitialized()
    .defaultBinaryMessenger
    .setMockMessageHandler(
      'flutter/assets',
      (_) => Completer<ByteData?>().future,
    );

/// Serves [assets] by their path. Every other asset keeps loading.
void serveAssets(Map<String, FutureOr<ByteData>> assets) =>
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMessageHandler(
          'flutter/assets',
          (message) => switch (const StringCodec().decodeMessage(message)) {
            'AssetManifest.bin' => Future.value(
              const StandardMessageCodec().encodeMessage(<String, Object>{}),
            ),
            final path => switch (assets[path]) {
              final asset? => Future<ByteData>.value(asset),
              null => Completer<ByteData?>().future,
            },
          },
        );

/// Creates an image file filled with [color], and [ground] in its lower third.
Future<ByteData> createImage(Color color, {Color? ground}) async {
  final recorder = PictureRecorder();
  Canvas(recorder)
    ..drawColor(color, .src)
    ..drawRect(
      const Rect.fromLTWH(0, 6, 9, 3),
      Paint()..color = ground ?? color,
    );
  final picture = recorder.endRecording();
  final image = await picture.toImage(9, 9).whenComplete(picture.dispose);
  return (await image.toByteData(format: .png).whenComplete(image.dispose))!;
}

/// The colors of a [button] in its current state.
({Color? background, Color? foreground}) buttonColors(
  WidgetTester tester,
  Finder button,
) {
  final widget = tester.widget<FilledButton>(button);
  final states = <WidgetState>{if (!widget.enabled) WidgetState.disabled};
  return (
    background: widget.style?.backgroundColor?.resolve(states),
    foreground: widget.style?.foregroundColor?.resolve(states),
  );
}

/// Image decoding and color extraction run outside the fake test clock.
Future<void> pumpUntil(
  WidgetTester tester,
  String description,
  bool Function() ready,
) async {
  final elapsed = Stopwatch()..start();
  while (!ready()) {
    if (elapsed.elapsed > const Duration(seconds: 5)) {
      fail('Timed out waiting for $description.');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

Future<void> waitForDecodingError(WidgetTester tester, String path) async {
  final stream = AssetImage(path).resolve(ImageConfiguration.empty);
  var failed = false;
  final listener = ImageStreamListener(
    (image, _) => image.dispose(),
    onError: (_, _) => failed = true,
  );
  stream.addListener(listener);
  addTearDown(() => stream.removeListener(listener));
  await pumpUntil(tester, '$path to fail decoding', () => failed);
}

CountdownColors muted(Color seed) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: .dark,
    dynamicSchemeVariant: .neutral,
  );
  return (
    background: scheme.primaryContainer,
    foreground: scheme.onPrimaryContainer,
  );
}

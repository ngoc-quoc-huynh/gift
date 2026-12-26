import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';

import '../../mocks.dart';

void main() {
  final nfcManager = MockNfcManager();
  final logger = MockLoggerRepository();
  final repository = NfcManagerNfcRepository(nfcManager, logger);

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(const FormatException());
    registerFallbackValue(StackTrace.empty);
  });

  tearDown(() {
    reset(nfcManager);
    reset(logger);
  });

  When<Stream<HostCardEmulationStatus>> whenStartEmulation() => when(
    () => nfcManager.startEmulation(
      aid: any(named: 'aid'),
      pin: any(named: 'pin'),
    ),
  );

  When<Future<void>> whenOpenNfcSettings() => when(nfcManager.openNfcSettings);

  test('isEnabled returns the NFC state.', () async {
    when(nfcManager.isNfcEnabled).thenAnswer((_) async => true);
    expect(await repository.isEnabled(), isTrue);

    when(nfcManager.isNfcEnabled).thenAnswer((_) async => false);
    expect(await repository.isEnabled(), isFalse);
  });

  test(
    'isEnabled turns a platform failure into NfcUnavailableException.',
    () async {
      final error = PlatformException(code: 'NFC');
      when(nfcManager.isNfcEnabled).thenAnswer((_) async => throw error);

      await expectLater(
        repository.isEnabled(),
        throwsA(isA<NfcUnavailableException>()),
      );
      verify(
        () => logger.logError(
          any(),
          error: error,
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );

  test('openSettings opens the NFC settings.', () async {
    whenOpenNfcSettings().thenAnswer((_) => Future<void>.value());

    await repository.openSettings();

    verify(nfcManager.openNfcSettings).called(1);
  });

  test(
    'openSettings turns an NFC failure into NfcSettingsException.',
    () async {
      const error = NfcUnknownException(code: 'NFC_SETTINGS_UNAVAILABLE');
      whenOpenNfcSettings().thenAnswer((_) async => throw error);

      await expectLater(
        repository.openSettings(),
        throwsA(isA<NfcSettingsException>()),
      );
      verify(
        () => logger.logError(
          any(),
          error: error,
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );

  test('startEmulation encodes aid and pin like gift_keys.', () async {
    whenStartEmulation().thenAnswer((_) => const Stream.empty());

    await repository
        .startEmulation(aid: 'F000000001', pin: '1234')
        .drain<void>();

    final captured = verify(
      () => nfcManager.startEmulation(
        aid: captureAny(named: 'aid'),
        pin: captureAny(named: 'pin'),
      ),
    ).captured;
    expect(captured, [
      [0xF0, 0x00, 0x00, 0x00, 0x01],
      // '1234' -> UTF-8 31 32 33 34 -> hex "31323334" -> UTF-8.
      [0x33, 0x31, 0x33, 0x32, 0x33, 0x33, 0x33, 0x34],
    ]);
  });

  test('startEmulation maps the emulation status.', () async {
    whenStartEmulation().thenAnswer(
      (_) => Stream.fromIterable([
        HostCardEmulationStatus.wrongPin,
        HostCardEmulationStatus.invalidAid,
        HostCardEmulationStatus.invalidCommand,
        HostCardEmulationStatus.functionNotSupported,
        HostCardEmulationStatus.pinVerified,
        HostCardEmulationStatus.tagDisconnected,
      ]),
    );

    expect(
      await repository.startEmulation(aid: 'F000000001', pin: '1234').toList(),
      [
        NfcStatus.error,
        NfcStatus.error,
        NfcStatus.error,
        NfcStatus.error,
        NfcStatus.success,
        NfcStatus.idle,
      ],
    );
  });

  test(
    'startEmulation logs NFC errors and turns them into NfcEmulationException.',
    () async {
      const error = NfcUnknownException(code: 'PIN_BLOCKED');
      whenStartEmulation().thenAnswer((_) => Stream.error(error));

      await expectLater(
        repository.startEmulation(aid: 'F000000001', pin: '1234'),
        emitsError(isA<NfcEmulationException>()),
      );
      verify(
        () => logger.logError(
          any(),
          error: error,
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );

  test('startEmulation passes other errors through unlogged.', () async {
    whenStartEmulation().thenAnswer((_) => Stream.error(StateError('bug')));

    await expectLater(
      repository.startEmulation(aid: 'F000000001', pin: '1234'),
      emitsError(isA<StateError>()),
    );
    verifyNever(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    );
  });
}

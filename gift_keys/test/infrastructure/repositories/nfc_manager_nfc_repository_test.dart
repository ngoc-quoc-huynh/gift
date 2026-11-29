import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:gift_keys/infrastructure/repositories/nfc_manager_nfc_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';

import '../../mocks.dart';

void main() {
  final nfcManager = MockNfcManager();
  final loggerRepository = MockLoggerRepository();
  final repository = NfcManagerNfcRepository(nfcManager, loggerRepository);

  tearDown(() {
    reset(nfcManager);
    reset(loggerRepository);
  });

  group('isEnabled', () {
    test('returns true correctly.', () async {
      when(nfcManager.isNfcEnabled).thenAnswer((_) async => true);

      final result = await repository.isEnabled();

      expect(result, isTrue);
      verify(nfcManager.isNfcEnabled).called(1);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('returns false correctly.', () async {
      when(nfcManager.isNfcEnabled).thenAnswer((_) async => false);

      final result = await repository.isEnabled();

      expect(result, isFalse);
      verify(nfcManager.isNfcEnabled).called(1);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test(
      'throws NfcUnavailableException if PlatformException is thrown.',
      () async {
        final exception = PlatformException(code: 'error');
        when(nfcManager.isNfcEnabled).thenThrow(exception);

        await expectLater(
          repository.isEnabled(),
          throwsA(const NfcUnavailableException()),
        );
        verify(
          () => loggerRepository.logError(
            any(),
            error: exception,
            stackTrace: any(named: 'stackTrace'),
          ),
        ).called(1);
      },
    );
  });

  group('watchTags', () {
    test('emits nothing if no tags are discovered.', () async {
      when(nfcManager.startDiscovery).thenAnswer((_) => const Stream.empty());

      await expectLater(repository.watchTags(), emitsInOrder([]));
      verify(nfcManager.startDiscovery).called(1);
      verifyNever(() => loggerRepository.logInfo(any()));
    });

    test('emits correctly when tags are discovered.', () async {
      when(
        nfcManager.startDiscovery,
      ).thenAnswer((_) => Stream.fromIterable(['tag1']));

      await expectLater(repository.watchTags(), emitsInOrder([null]));
      verify(nfcManager.startDiscovery).called(1);
      final message = verify(
        () => loggerRepository.logInfo(captureAny()),
      ).captured.single;
      expect(message, isNot(contains('tag1')));
    });

    test('logs and skips per-tag errors.', () async {
      final controller = StreamController<String>()
        ..addError(const TagConnectionException())
        ..addError(const IsoDepNotSupportedException())
        // The plugin also reports other per-tag reader errors this way.
        ..addError(const NfcUnknownException(code: 'NFC_ERROR'))
        ..add('tag1');
      unawaited(controller.close());
      when(nfcManager.startDiscovery).thenAnswer((_) => controller.stream);

      await expectLater(
        repository.watchTags(),
        emitsInOrder([null, emitsDone]),
      );
      verify(
        () => loggerRepository.logError(
          any(),
          error: any(named: 'error', that: isA<NfcException>()),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(3);
    });

    test(
      'emits NfcUnavailableException if discovery cannot start.',
      () async {
        when(nfcManager.startDiscovery).thenAnswer(
          (_) => Stream.error(const NfcNotSupportedException()),
        );

        await expectLater(
          repository.watchTags(),
          emitsError(const NfcUnavailableException()),
        );
        verify(
          () => loggerRepository.logError(
            any(),
            error: const NfcNotSupportedException(),
            stackTrace: any(named: 'stackTrace'),
          ),
        ).called(1);
      },
    );

    test('forwards errors that are not NfcException.', () async {
      final error = StateError('error');
      when(nfcManager.startDiscovery).thenAnswer((_) => Stream.error(error));

      await expectLater(repository.watchTags(), emitsError(error));
      verifyNever(
        () => loggerRepository.logError(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      );
    });
  });

  group('sendCommand', () {
    const aid = 'F000000001';

    test('returns true if response is ok.', () async {
      when(
        () => nfcManager.sendCommand(
          .selectAid(aid.hexToBytes()),
        ),
      ).thenAnswer(
        (_) async =>
            ApduResponse.fromUint8List(Uint8List.fromList([0x90, 0x00])),
      );

      final result = await repository.sendCommand(
        const SelectAidCommand(aid),
      );

      expect(result, isTrue);
      verify(
        () => nfcManager.sendCommand(
          .selectAid(aid.hexToBytes()),
        ),
      ).called(1);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('returns false if response is not ok.', () async {
      when(
        () => nfcManager.sendCommand(
          .selectAid(aid.hexToBytes()),
        ),
      ).thenAnswer(
        (_) async =>
            ApduResponse.fromUint8List(Uint8List.fromList([0x6A, 0x82])),
      );

      final result = await repository.sendCommand(
        const SelectAidCommand(aid),
      );

      expect(result, isFalse);
      verify(
        () => nfcManager.sendCommand(
          .selectAid(aid.hexToBytes()),
        ),
      ).called(1);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('throws NfcConnectionException if NfcException is thrown.', () async {
      when(
        () => nfcManager.sendCommand(
          .selectAid(aid.hexToBytes()),
        ),
      ).thenThrow(const TagConnectionException());

      await expectLater(
        repository.sendCommand(const SelectAidCommand(aid)),
        throwsA(const NfcConnectionException()),
      );
      verify(
        () => loggerRepository.logError(
          any(),
          error: const TagConnectionException(),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test(
      'throws NfcConnectionException if command data is invalid.',
      () async {
        await expectLater(
          repository.sendCommand(const SelectAidCommand('F00000000')),
          throwsA(const NfcConnectionException()),
        );
        verify(
          () => loggerRepository.logError(
            any(),
            error: any(named: 'error', that: isA<FormatException>()),
            stackTrace: any(named: 'stackTrace'),
          ),
        ).called(1);
      },
    );
  });
}

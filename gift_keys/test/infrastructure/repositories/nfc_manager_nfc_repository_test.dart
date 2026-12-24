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

  VerificationResult verifyErrorLogged(Matcher error) => verify(
    () => loggerRepository.logError(
      any(),
      error: any(named: 'error', that: error),
      stackTrace: any(named: 'stackTrace'),
    ),
  );

  group('isEnabled', () {
    for (final (state, enabled) in [('on', true), ('off', false)]) {
      test('returns $enabled when NFC is $state.', () async {
        when(nfcManager.isNfcEnabled).thenAnswer((_) async => enabled);

        expect(await repository.isEnabled(), enabled);
        verify(() => loggerRepository.logInfo(any())).called(1);
      });
    }

    test(
      'throws NfcUnavailableException when PlatformException is thrown.',
      () async {
        final exception = PlatformException(code: 'error');
        when(nfcManager.isNfcEnabled).thenThrow(exception);

        await expectLater(
          repository.isEnabled(),
          throwsA(const NfcUnavailableException()),
        );
        verifyErrorLogged(equals(exception)).called(1);
      },
    );
  });

  group('watchTags', () {
    test('emits nothing when no tags are discovered.', () async {
      when(nfcManager.startDiscovery).thenAnswer((_) => const Stream.empty());

      await expectLater(repository.watchTags(), emitsDone);
    });

    test('emits once per tag and keeps the tag out of the log.', () async {
      when(
        nfcManager.startDiscovery,
      ).thenAnswer((_) => Stream.fromIterable(['tag1', 'tag2']));

      await expectLater(
        repository.watchTags(),
        emitsInOrder([null, null, emitsDone]),
      );
      final messages = verify(
        () => loggerRepository.logInfo(captureAny()),
      ).captured;
      expect(messages, [isNot(contains('tag1')), isNot(contains('tag2'))]);
    });

    test('logs and skips unsupported tags and reader errors.', () async {
      final controller = StreamController<String>()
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
      verifyErrorLogged(isA<NfcException>()).called(2);
    });

    test(
      'emits NfcConnectionException and keeps listening when a tag is lost '
      'while connecting.',
      () async {
        final controller = StreamController<String>()
          ..addError(const TagConnectionException())
          ..add('tag1');
        unawaited(controller.close());
        when(nfcManager.startDiscovery).thenAnswer((_) => controller.stream);

        await expectLater(
          repository.watchTags(),
          emitsInOrder([
            emitsError(const NfcConnectionException()),
            null,
            emitsDone,
          ]),
        );
        verifyErrorLogged(equals(const TagConnectionException())).called(1);
      },
    );

    test(
      'emits NfcUnavailableException when discovery cannot start.',
      () async {
        when(nfcManager.startDiscovery).thenAnswer(
          (_) => Stream.error(const NfcNotSupportedException()),
        );

        await expectLater(
          repository.watchTags(),
          emitsError(const NfcUnavailableException()),
        );
        verifyErrorLogged(
          equals(const NfcNotSupportedException()),
        ).called(1);
      },
    );

    test('forwards errors that are not NfcException.', () async {
      final error = StateError('error');
      when(nfcManager.startDiscovery).thenAnswer((_) => Stream.error(error));

      await expectLater(repository.watchTags(), emitsError(error));
    });
  });

  group('sendCommand', () {
    const aid = 'F000000001';

    for (final (name, command, apdu, payload) in [
      (
        'SELECT',
        const SelectAidCommand(aid),
        ApduCommand.selectAid(aid.hexToBytes()),
        aid,
      ),
      (
        'VERIFY',
        const VerifyPinCommand('4567'),
        ApduCommand.verifyPin(Uint8List.fromList('34353637'.codeUnits)),
        '34353637',
      ),
    ]) {
      void expectRedacted(List<Object?> entries) {
        final output = entries.join(' ');
        for (final value in {
          command.data,
          payload,
          payload.hexToBytes().toString(),
          payload.codeUnits.toString(),
        }) {
          expect(output, isNot(contains(value)));
        }
      }

      for (final (status, statusWord, ok) in [
        ('accepted', [0x90, 0x00], true),
        ('rejected', [0x6A, 0x82], false),
      ]) {
        test(
          '$name returns $ok for $status commands without logging the payload.',
          () async {
            when(() => nfcManager.sendCommand(apdu)).thenAnswer(
              (_) async =>
                  ApduResponse.fromUint8List(Uint8List.fromList(statusWord)),
            );

            expect(await repository.sendCommand(command), ok);
            final messages = verify(
              () => loggerRepository.logInfo(captureAny()),
            ).captured;
            expect(messages, hasLength(1));
            expectRedacted(messages);
          },
        );
      }

      test('$name keeps credentials and payloads out of error logs.', () async {
        when(() => nfcManager.sendCommand(apdu)).thenThrow(
          FormatException('Invalid command', payload),
        );
        await expectLater(
          repository.sendCommand(command),
          throwsA(const NfcConnectionException()),
        );
        expectRedacted(
          verify(
            () => loggerRepository.logError(
              captureAny(),
              error: captureAny(named: 'error'),
              stackTrace: any(named: 'stackTrace'),
            ),
          ).captured,
        );
      });
    }

    When<Future<ApduResponse>> whenSelectAid() =>
        when(() => nfcManager.sendCommand(.selectAid(aid.hexToBytes())));

    test(
      'throws NfcConnectionException when NfcException is thrown.',
      () async {
        whenSelectAid().thenThrow(const TagConnectionException());

        await expectLater(
          repository.sendCommand(const SelectAidCommand(aid)),
          throwsA(const NfcConnectionException()),
        );
        verifyErrorLogged(equals(TagConnectionException)).called(1);
      },
    );

    test(
      'throws NfcConnectionException when command data is invalid.',
      () async {
        await expectLater(
          repository.sendCommand(const SelectAidCommand('F00000000')),
          throwsA(const NfcConnectionException()),
        );
        verifyErrorLogged(equals(FormatException)).called(1);
      },
    );

    test(
      'throws NfcConnectionException when the PIN is too long to encode.',
      () async {
        await expectLater(
          repository.sendCommand(VerifyPinCommand('0' * 128)),
          throwsA(const NfcConnectionException()),
        );
        verifyErrorLogged(equals(FormatException)).called(1);
      },
    );
  });
}

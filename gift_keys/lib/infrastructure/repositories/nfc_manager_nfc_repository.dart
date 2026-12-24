import 'dart:async';

import 'package:flutter/services.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';
import 'package:gift_keys/infrastructure/dtos/apdu_command_extension.dart';
import 'package:nfc_manager/nfc_manager.dart';

final class const NfcManagerNfcRepository(
  final NfcManager _nfcManager,
  final LoggerRepository _loggerRepository,
) implements NfcRepository {
  @override
  Future<bool> isEnabled() async {
    try {
      final isEnabled = await _nfcManager.isNfcEnabled();
      _loggerRepository.logInfo('Checked if NFC is enabled: $isEnabled');

      return isEnabled;
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logError(
        'Checking if NFC is enabled failed.',
        error: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const NfcUnavailableException(), stackTrace);
    }
  }

  @override
  Stream<void> watchTags() => _nfcManager.startDiscovery().transform(
    StreamTransformer<String, void>.fromHandlers(
      handleData: (_, sink) {
        _loggerRepository.logInfo('Discovered NFC tag.');
        sink.add(null);
      },
      handleError: _onDiscoveryError,
    ),
  );

  void _onDiscoveryError(
    Object error,
    StackTrace stackTrace,
    EventSink<void> sink,
  ) {
    switch (error) {
      // Discovery keeps running after these per-tag errors.
      case TagConnectionException():
        _loggerRepository.logError(
          'Connecting to the NFC tag failed.',
          error: error,
          stackTrace: stackTrace,
        );
        sink.addError(const NfcConnectionException(), stackTrace);
      // An unknown error can also mean discovery could not start; the stream
      // then closes.
      case IsoDepNotSupportedException() || NfcUnknownException():
        _loggerRepository.logError(
          'NFC reader reported an error.',
          error: error,
          stackTrace: stackTrace,
        );
      case NfcException():
        _loggerRepository.logError(
          'NFC discovery failed.',
          error: error,
          stackTrace: stackTrace,
        );
        sink.addError(const NfcUnavailableException(), stackTrace);
      default:
        sink.addError(error, stackTrace);
    }
  }

  @override
  Future<bool> sendCommand(NfcCommand command) async {
    try {
      final response = await _nfcManager.sendCommand(
        ApduCommandExtension.fromDomain(command),
      );

      final result = response.isSuccess;
      _loggerRepository.logInfo(
        'Sent ${command.runtimeType} with response: $result',
      );

      return result;
    } on NfcException catch (e, stackTrace) {
      _failSendCommand(e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _failSendCommand(e, stackTrace);
    }
  }

  Never _failSendCommand(Exception e, StackTrace stackTrace) {
    _loggerRepository.logError(
      'Sending NFC command failed.',
      // Exception messages and FormatException.source can contain the APDU.
      error: e.runtimeType,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const NfcConnectionException(), stackTrace);
  }
}

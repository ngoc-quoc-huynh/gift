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
  Stream<String> watchTags() => _nfcManager.startDiscovery().transform(
    StreamTransformer.fromHandlers(
      handleData: (tag, sink) {
        _loggerRepository.logInfo('Discovered NFC tag.');
        sink.add(tag);
      },
      handleError: _onDiscoveryError,
    ),
  );

  void _onDiscoveryError(
    Object error,
    StackTrace stackTrace,
    EventSink<String> sink,
  ) {
    switch (error) {
      // Discovery keeps running after these per-tag errors. An unknown error
      // can also mean discovery could not start; the stream then closes.
      case TagConnectionException() ||
          IsoDepNotSupportedException() ||
          NfcUnknownException():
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
      _loggerRepository.logInfo('Sent NFC command with response: $result');

      return result;
    } on NfcException catch (e, stackTrace) {
      _fail(e, stackTrace);
    } on FormatException catch (_, stackTrace) {
      // The original message contains the command data, e.g. the AID.
      _fail(const FormatException('Invalid NFC command data.'), stackTrace);
    }
  }

  Never _fail(Exception e, StackTrace stackTrace) {
    _loggerRepository.logError(
      'Sent NFC command failed.',
      error: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const NfcConnectionException(), stackTrace);
  }
}

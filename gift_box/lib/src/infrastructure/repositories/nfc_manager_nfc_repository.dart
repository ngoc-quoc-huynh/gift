import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:gift_box/src/domain/exceptions/nfc_exception.dart';
import 'package:gift_box/src/domain/models/nfc_status.dart';
import 'package:gift_box/src/domain/repositories/logger_repository.dart';
import 'package:gift_box/src/domain/repositories/nfc_repository.dart';
import 'package:nfc_manager/nfc_manager.dart';

/// Uses the phone's NFC through the `nfc_manager` package.
final class const NfcManagerNfcRepository(
  final NfcManager _nfcManager,
  final LoggerRepository _loggerRepository,
) implements NfcRepository {
  @override
  Future<bool> isEnabled() async {
    try {
      return await _nfcManager.isNfcEnabled();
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
  Future<void> openSettings() async {
    try {
      await _nfcManager.openNfcSettings();
    } on NfcException catch (e, stackTrace) {
      _loggerRepository.logError(
        'Opening the NFC settings failed.',
        error: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const NfcSettingsException(), stackTrace);
    }
  }

  @override
  Stream<NfcStatus> startEmulation({
    required String aid,
    required String pin,
  }) => _nfcManager
      .startEmulation(
        aid: aid.hexToBytes(),
        // gift_keys sends the PIN as UTF-8 of its hex-encoded UTF-8 bytes.
        pin: utf8.encode(utf8.encode(pin).toHex()),
      )
      .map(
        (status) => switch (status) {
          .invalidCommand ||
          .invalidAid ||
          .wrongPin ||
          .functionNotSupported => NfcStatus.error,
          .pinVerified => NfcStatus.success,
          _ => NfcStatus.idle,
        },
      )
      .handleError(
        (Object e, StackTrace stackTrace) {
          _loggerRepository.logError(
            'Card emulation stopped.',
            error: e,
            stackTrace: stackTrace,
          );
          Error.throwWithStackTrace(const NfcEmulationException(), stackTrace);
        },
        test: (e) => e is NfcException,
      );
}

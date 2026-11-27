import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/models/nfc_command.dart' as domain;
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';
import 'package:gift_keys/infrastructure/dtos/apdu_command_extension.dart';
import 'package:nfc_manager/nfc_manager.dart';

final class NfcManagerNfcRepository implements NfcRepository {
  const NfcManagerNfcRepository(this._nfcManager, this._loggerRepository);

  final NfcManager _nfcManager;
  final LoggerRepository _loggerRepository;

  @override
  Future<bool> isEnabled() async {
    final isEnabled = await _nfcManager.isNfcEnabled();
    _loggerRepository.logInfo('Checked if NFC is enabled: $isEnabled');

    return isEnabled;
  }

  @override
  Stream<String> startDiscovery() => _nfcManager.startDiscovery().map((tag) {
    _loggerRepository.logInfo('Discovered NFC tag: $tag');
    return tag;
  });

  @override
  Future<bool> sendCommand(domain.NfcCommand nfcCommand) async {
    try {
      final response = await _nfcManager.sendCommand(
        ApduCommandExtension.fromDomain(nfcCommand),
      );

      final result = response.isSuccess;
      _loggerRepository.logInfo('Sent NFC command with response: $result');

      return result;
    } on NfcException catch (e, stackTrace) {
      _loggerRepository.logException(
        'Sent NFC command failed.',
        exception: e,
        stackTrace: stackTrace,
      );

      Error.throwWithStackTrace(const NfcConnectionException(), stackTrace);
    }
  }
}

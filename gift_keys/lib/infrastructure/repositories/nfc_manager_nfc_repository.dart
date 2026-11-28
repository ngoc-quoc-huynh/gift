import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/models/nfc_command.dart' as domain;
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
    final isEnabled = await _nfcManager.isNfcEnabled();
    _loggerRepository.logInfo('Checked if NFC is enabled: $isEnabled');

    return isEnabled;
  }

  @override
  Stream<String> watchTags() => _nfcManager.startDiscovery().map((tag) {
    _loggerRepository.logInfo('Discovered NFC tag: $tag');
    return tag;
  });

  @override
  Future<bool> sendCommand(domain.NfcCommand command) async {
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
    _loggerRepository.logException(
      'Sent NFC command failed.',
      exception: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const NfcConnectionException(), stackTrace);
  }
}

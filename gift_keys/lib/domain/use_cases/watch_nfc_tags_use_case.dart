import 'package:gift_keys/domain/repositories/nfc_repository.dart';

class const WatchNfcTagsUseCase(final NfcRepository _nfcRepository) {
  Stream<String> call() => _nfcRepository.startDiscovery();
}

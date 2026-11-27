import 'package:gift_keys/domain/repositories/nfc_repository.dart';

final class WatchNfcTagsUseCase {
  const WatchNfcTagsUseCase(this._nfcRepository);

  final NfcRepository _nfcRepository;

  Stream<String> call() => _nfcRepository.startDiscovery();
}

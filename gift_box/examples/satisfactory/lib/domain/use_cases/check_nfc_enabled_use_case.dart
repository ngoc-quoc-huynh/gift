import 'package:gift_box/domain.dart';

class CheckNfcEnabledUseCase {
  const CheckNfcEnabledUseCase(this._nfcRepository);

  final NfcRepository _nfcRepository;

  Future<bool> call() => _nfcRepository.isEnabled();
}

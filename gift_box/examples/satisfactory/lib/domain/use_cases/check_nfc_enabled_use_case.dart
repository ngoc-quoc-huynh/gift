import 'package:gift_box/domain.dart';

class const CheckNfcEnabledUseCase(final NfcRepository _nfcRepository) {
  Future<bool> call() => _nfcRepository.isEnabled();
}

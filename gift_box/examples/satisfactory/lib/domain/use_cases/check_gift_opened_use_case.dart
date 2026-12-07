import 'package:gift_box_satisfactory/domain/repositories/gift_repository.dart';

class const CheckGiftOpenedUseCase(final GiftRepository _giftRepository) {
  Future<bool> call() => _giftRepository.isOpened();
}

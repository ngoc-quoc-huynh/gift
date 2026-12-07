import 'package:gift_box_satisfactory/domain/repositories/gift_repository.dart';

class const MarkGiftOpenedUseCase(final GiftRepository _giftRepository) {
  Future<void> call() => _giftRepository.markOpened();
}

import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const LoadAdaAudioUseCase(final ShopRepository _shopRepository) {
  Future<AdaAudio> call(ShopItemId id) => _shopRepository.loadAdaAudio(id);
}

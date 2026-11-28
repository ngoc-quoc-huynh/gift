import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop_item_dto.dart';

void main() {
  const dto = ShopItemDto(
    id: 'ada',
    price: 2,
    audio: AdaAudio('assets/audios/ada/ada.mp3', [TranscriptSegment()]),
  );

  test(
    'toMeta keeps the fields and sets the purchase state.',
    () => expect(
      dto.toMeta(isPurchased: true),
      const ShopItemMeta(
        id: 'ada',
        price: 2,
        isPurchased: true,
      ),
    ),
  );

  test(
    'toItem keeps id and price.',
    () => expect(
      dto.toItem(),
      const ShopItem(id: 'ada', price: 2),
    ),
  );
}

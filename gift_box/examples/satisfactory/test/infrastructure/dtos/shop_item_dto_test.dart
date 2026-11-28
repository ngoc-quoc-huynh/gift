import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop_item_dto.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';

void main() {
  const dto = ShopItemDto(
    id: 'ada',
    price: 2,
    asset: Asset.ada,
    metaHeight: 50,
    height: 100,
    audio: AdaAudio('assets/audios/ada/ada.mp3', [TranscriptSegment()]),
  );

  test(
    'toMeta uses the meta height.',
    () => expect(
      dto.toMeta(isPurchased: true),
      const ShopItemMeta(
        id: 'ada',
        price: 2,
        asset: Asset.ada,
        height: 50,
        isPurchased: true,
      ),
    ),
  );

  test(
    'toItem uses the detail height.',
    () => expect(
      dto.toItem(),
      const ShopItem(id: 'ada', price: 2, asset: Asset.ada, height: 100),
    ),
  );
}

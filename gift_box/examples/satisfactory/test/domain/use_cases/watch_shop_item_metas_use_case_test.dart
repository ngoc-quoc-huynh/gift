import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_shop_item_metas_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the metas stream.', () {
    final shopRepository = MockShopRepository();
    const metas = [
      ShopItemMeta(
        id: ShopItemId.ada,
        price: 2,
        isPurchased: false,
      ),
    ];
    when(shopRepository.watchMetas).thenAnswer((_) => Stream.value(metas));

    expect(WatchShopItemMetasUseCase(shopRepository)(), emits(metas));
  });
}

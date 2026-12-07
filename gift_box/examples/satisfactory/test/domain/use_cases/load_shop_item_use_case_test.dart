import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_shop_item_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the item.', () async {
    final shopRepository = MockShopRepository();
    const item = ShopItem(id: ShopItemId.ada, price: 2);
    when(() => shopRepository.loadItem(ShopItemId.ada))
        .thenAnswer((_) async => item);

    expect(await LoadShopItemUseCase(shopRepository)(ShopItemId.ada), item);
  });
}

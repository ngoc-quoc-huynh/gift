import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_purchased_items_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the purchased items.', () async {
    final shopRepository = MockShopRepository();
    when(
      shopRepository.loadPurchasedItems,
    ).thenAnswer((_) async => {ShopItem.ada});

    expect(await LoadPurchasedItemsUseCase(shopRepository).call(), {
      ShopItem.ada,
    });
  });
}

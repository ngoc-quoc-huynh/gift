import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_purchased_items_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the purchased items stream.', () {
    final shopRepository = MockShopRepository();
    when(
      shopRepository.watchPurchasedItems,
    ).thenAnswer((_) => Stream.value({ShopItem.ada}));

    expect(
      WatchPurchasedItemsUseCase(shopRepository).call(),
      emits({ShopItem.ada}),
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_purchased_item_ids_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the purchased ids stream.', () {
    final shopRepository = MockShopRepository();
    when(
      shopRepository.watchPurchasedItemIds,
    ).thenAnswer((_) => Stream.value({ShopItemId.ada}));

    expect(
      WatchPurchasedItemIdsUseCase(shopRepository)(),
      emits({ShopItemId.ada}),
    );
  });
}

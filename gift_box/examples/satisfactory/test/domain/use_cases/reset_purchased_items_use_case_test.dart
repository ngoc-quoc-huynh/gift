import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/reset_purchased_items_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('resets the purchases.', () async {
    final shopRepository = MockShopRepository();
    when(
      shopRepository.resetPurchasedItems,
    ).thenAnswer((_) => Future<void>.value());

    await ResetPurchasedItemsUseCase(shopRepository)();

    verify(shopRepository.resetPurchasedItems).called(1);
  });
}

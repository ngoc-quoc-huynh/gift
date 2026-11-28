import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('buys the item.', () async {
    final shopRepository = MockShopRepository();
    when(
      () => shopRepository.buyItem('ada'),
    ).thenAnswer((_) => Future<void>.value());

    await BuyShopItemUseCase(shopRepository)('ada');

    verify(() => shopRepository.buyItem('ada')).called(1);
  });
}

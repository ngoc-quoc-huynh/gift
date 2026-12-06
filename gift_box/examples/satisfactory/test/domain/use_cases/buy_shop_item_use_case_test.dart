import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final shopRepository = MockShopRepository();

  setUp(() {
    when(
      () => shopRepository.buyItem(any()),
    ).thenAnswer((_) => Future<void>.value());
    when(
      shopRepository.resetPurchasedItems,
    ).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(shopRepository));

  test('buys a normal item without resetting.', () async {
    await BuyShopItemUseCase(shopRepository)('ada');

    verify(() => shopRepository.buyItem('ada')).called(1);
    verifyNever(shopRepository.resetPurchasedItems);
  });

  test('buys the reset item, then resets the purchases.', () async {
    await BuyShopItemUseCase(shopRepository)('reset');

    verifyInOrder([
      () => shopRepository.buyItem('reset'),
      shopRepository.resetPurchasedItems,
    ]);
  });

  test('does not reset when buying the reset item fails.', () async {
    when(
      () => shopRepository.buyItem('reset'),
    ).thenThrow(Exception('failed'));

    await expectLater(
      BuyShopItemUseCase(shopRepository)('reset'),
      throwsException,
    );

    verifyNever(shopRepository.resetPurchasedItems);
  });
}

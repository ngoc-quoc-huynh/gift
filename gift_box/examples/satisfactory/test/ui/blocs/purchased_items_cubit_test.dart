import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final loadPurchasedItemIds = MockLoadPurchasedItemIdsUseCase();

  blocTest<PurchasedItemsCubit, PurchasedItemsState>(
    'load emits the purchased ids.',
    setUp: () => when(
      loadPurchasedItemIds.call,
    ).thenAnswer((_) async => {ShopItemId.ada}),
    build: () => PurchasedItemsCubit(loadPurchasedItemIds),
    act: (cubit) => cubit.load(),
    expect: () => const [
      PurchasedItemsLoadOnSuccess({ShopItemId.ada}),
    ],
  );
}

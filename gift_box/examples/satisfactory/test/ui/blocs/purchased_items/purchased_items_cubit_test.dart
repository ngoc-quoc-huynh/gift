import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchPurchasedItemIds = MockWatchPurchasedItemIdsUseCase();

  tearDown(() => reset(watchPurchasedItemIds));

  blocTest<PurchasedItemsCubit, PurchasedItemsState>(
    'watch emits every purchase change.',
    setUp: () => when(watchPurchasedItemIds.call).thenAnswer(
      (_) => Stream.fromIterable([
        <ShopItemId>{},
        {ShopItemId.ada},
      ]),
    ),
    build: () => PurchasedItemsCubit(watchPurchasedItemIds),
    act: (cubit) => cubit.watch(),
    expect: () => const [
      PurchasedItemsLoadOnSuccess({}),
      PurchasedItemsLoadOnSuccess({ShopItemId.ada}),
    ],
  );
}

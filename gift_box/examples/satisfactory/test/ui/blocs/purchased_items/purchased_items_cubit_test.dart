import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchPurchasedItems = MockWatchPurchasedItemsUseCase();

  tearDown(() => reset(watchPurchasedItems));

  blocTest<PurchasedItemsCubit, PurchasedItemsState>(
    'watch emits every purchase change.',
    setUp: () => when(watchPurchasedItems.call).thenAnswer(
      (_) => Stream.fromIterable([
        <ShopItem>{},
        {ShopItem.ada},
      ]),
    ),
    build: () => PurchasedItemsCubit(watchPurchasedItems),
    act: (cubit) => cubit.watch(),
    expect: () => const [
      PurchasedItemsLoadOnSuccess({}),
      PurchasedItemsLoadOnSuccess({ShopItem.ada}),
    ],
  );
}

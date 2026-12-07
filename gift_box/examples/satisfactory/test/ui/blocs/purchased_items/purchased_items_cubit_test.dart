import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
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

  blocTest<PurchasedItemsCubit, PurchasedItemsState>(
    'watch emits PurchasedItemsLoadOnFailure on a storage error.',
    setUp: () => when(
      watchPurchasedItemIds.call,
    ).thenAnswer((_) => Stream.error(const ShopStorageException())),
    build: () => PurchasedItemsCubit(watchPurchasedItemIds),
    act: (cubit) => cubit.watch(),
    expect: () => const [PurchasedItemsLoadOnFailure()],
  );

  test(
    'watch emits PurchasedItemsLoadOnFailure and rethrows unexpected errors.',
    () async {
      when(
        watchPurchasedItemIds.call,
      ).thenAnswer((_) => Stream.error(StateError('bug')));
      final cubit = PurchasedItemsCubit(watchPurchasedItemIds);
      addTearDown(cubit.close);
      final errors = <Object>[];

      await runZonedGuarded(cubit.watch, (error, _) => errors.add(error));
      await pumpEventQueue();

      expect(cubit.state, const PurchasedItemsLoadOnFailure());
      expect(errors, [isA<StateError>()]);
    },
  );
}

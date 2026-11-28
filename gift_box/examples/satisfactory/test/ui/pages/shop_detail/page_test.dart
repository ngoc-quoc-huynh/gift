import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas_cubit.dart';
import 'package:gift_box_satisfactory/ui/pages/error/page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/page.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadShopItem = MockLoadShopItemUseCase();
  final storage = MockStorage();
  const item = ShopItem(
    id: 'coffee-cup',
    price: 5,
  );

  setUpAll(() {
    when(
      // ignore: avoid-dynamic, since it is the method signature.
      () => storage.write(any(), any<dynamic>()),
    ).thenAnswer((_) => Future.value());
    HydratedBloc.storage = storage;
    Injector.instance.registerFactory<ShopItemCubit>(
      () => ShopItemCubit(loadShopItem),
    );
  });

  tearDownAll(() async {
    HydratedBloc.storage = null;
    await Injector.instance.reset();
  });

  testWidgets('disables checkout without enough coupons.', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    when(() => loadShopItem(item.id)).thenAnswer((_) async => item);

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: BlocProvider<HydratedIntCubit>(
            create: (_) =>
                HydratedIntCubit(initialState: 3, storageKey: 'coupon_amount'),
            child: ShopDetailPage(id: item.id),
          ),
        ),
      ),
    );
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows the error page for an unknown item.', (tester) async {
    when(
      () => loadShopItem('unknown'),
    ).thenThrow(const ShopItemNotFoundException());

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/shop/unknown',
            routes: [
              GoRoute(
                path: '/shop/:id',
                builder: (_, state) => BlocProvider<HydratedIntCubit>(
                  create: (_) => HydratedIntCubit(
                    initialState: 3,
                    storageKey: 'coupon_amount',
                  ),
                  child: ShopDetailPage(id: state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(ErrorPage), findsOneWidget);
  });

  testWidgets('keeps the coupons when the purchase fails.', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final watchShopItemMetas = MockWatchShopItemMetasUseCase();
    final buyShopItem = MockBuyShopItemUseCase();
    when(() => loadShopItem(item.id)).thenAnswer((_) async => item);
    when(watchShopItemMetas.call).thenAnswer((_) => const Stream.empty());
    when(() => buyShopItem(item.id)).thenThrow(const ShopStorageException());
    final coupons = HydratedIntCubit(
      initialState: 10,
      storageKey: 'coupon_amount',
    );
    addTearDown(coupons.close);

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/shop/${item.id}',
            routes: [
              GoRoute(
                path: '/shop/:id',
                builder: (_, state) => MultiBlocProvider(
                  providers: [
                    BlocProvider<HydratedIntCubit>.value(value: coupons),
                    BlocProvider<ShopItemMetasCubit>(
                      create: (_) => ShopItemMetasCubit(
                        watchShopItemMetas,
                        buyShopItem,
                        MockResetPurchasedItemsUseCase(),
                      ),
                    ),
                  ],
                  child: ShopDetailPage(id: state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();

    expect(coupons.state, 10);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}

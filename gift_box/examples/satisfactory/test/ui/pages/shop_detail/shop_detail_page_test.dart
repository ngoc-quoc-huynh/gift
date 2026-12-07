import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item/shop_item_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_purchase/shop_item_purchase_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/error/error_page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/shop_detail_page.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadShopItem = MockLoadShopItemUseCase();
  final buyShopItem = MockBuyShopItemUseCase();
  final storage = MockStorage();
  const item = ShopItem(
    id: 'coffee-cup',
    price: 5,
  );

  When<Future<ShopItem>> whenLoadShopItem(String id) =>
      when(() => loadShopItem(id));

  setUpAll(() {
    registerFallbackValue(const AdaAudioPlayMainEvent());
    when(
      // ignore: avoid-dynamic, since it is the method signature.
      () => storage.write(any(), any<dynamic>()),
    ).thenAnswer((_) => Future.value());
    HydratedBloc.storage = storage;
    Injector.instance
      ..registerFactory<ShopItemCubit>(() => ShopItemCubit(loadShopItem))
      ..registerFactory<ShopItemPurchaseCubit>(
        () => ShopItemPurchaseCubit(buyShopItem),
      );
  });

  tearDown(() {
    reset(loadShopItem);
    reset(buyShopItem);
  });

  tearDownAll(() async {
    HydratedBloc.storage = null;
    await Injector.instance.reset();
  });

  testWidgets('disables checkout without enough coupons.', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    whenLoadShopItem(item.id).thenAnswer((_) async => item);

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
    whenLoadShopItem('unknown').thenThrow(const ShopItemNotFoundException());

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
    whenLoadShopItem(item.id).thenAnswer((_) async => item);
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
                builder: (_, state) => BlocProvider<HydratedIntCubit>.value(
                  value: coupons,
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

  testWidgets('charges the coupons once the purchase is saved.', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    whenLoadShopItem(item.id).thenAnswer((_) async => item);
    when(() => buyShopItem(item.id)).thenAnswer((_) => Future<void>.value());
    final adaAudio = MockAdaAudioBloc();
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
                path: '/shop',
                builder: (_, _) => const SizedBox.shrink(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => MultiBlocProvider(
                      providers: [
                        BlocProvider<AdaAudioBloc>.value(value: adaAudio),
                        BlocProvider<HydratedIntCubit>.value(value: coupons),
                      ],
                      child: ShopDetailPage(id: state.pathParameters['id']!),
                    ),
                  ),
                ],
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

    expect(coupons.state, 5);
    expect(find.byType(ShopDetailPage), findsNothing);
    verify(
      () => adaAudio.add(
        any(
          that: isA<AdaAudioPlayUnlockEvent>().having(
            (event) => event.id,
            'id',
            item.id,
          ),
        ),
      ),
    ).called(1);
  });
}

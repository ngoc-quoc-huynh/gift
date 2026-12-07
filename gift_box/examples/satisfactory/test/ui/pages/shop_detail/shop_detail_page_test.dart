import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item/shop_item_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_purchase/shop_item_purchase_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/error/error_page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/shop_detail_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadShopItem = MockLoadShopItemUseCase();
  final buyShopItem = MockBuyShopItemUseCase();
  final couponBalance = MockCouponBalanceCubit();
  const item = ShopItem(
    id: ShopItemId.coffeeCup,
    price: 5,
  );

  When<Future<ShopItem>> whenLoadShopItem(ShopItemId id) =>
      when(() => loadShopItem(id));

  void stubState(CouponBalanceState state) => whenListen(
    couponBalance,
    const Stream<CouponBalanceState>.empty(),
    initialState: state,
  );

  void stubBalance(int amount) {
    final balance = CouponBalance(amount);
    stubState(CouponBalanceLoadOnSuccess(balance));
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    AdaAudioBloc? adaAudio,
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/shop/detail',
            routes: [
              GoRoute(
                path: '/shop',
                builder: (_, _) => const SizedBox.shrink(),
                routes: [
                  GoRoute(
                    path: 'detail',
                    builder: (_, _) => MultiBlocProvider(
                      providers: [
                        BlocProvider<AdaAudioBloc>.value(
                          value: adaAudio ?? MockAdaAudioBloc(),
                        ),
                        BlocProvider<CouponBalanceCubit>.value(
                          value: couponBalance,
                        ),
                      ],
                      child: const ShopDetailPage(id: ShopItemId.coffeeCup),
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
  }

  FilledButton findCheckOut(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  setUpAll(() {
    registerFallbackValue(const AdaAudioPlayMainEvent());
    Injector.instance
      ..registerFactory<ShopItemCubit>(() => ShopItemCubit(loadShopItem))
      ..registerFactory<ShopItemPurchaseCubit>(
        () => ShopItemPurchaseCubit(buyShopItem),
      );
  });

  setUp(() => whenLoadShopItem(item.id).thenAnswer((_) async => item));

  tearDown(() {
    reset(loadShopItem);
    reset(buyShopItem);
    reset(couponBalance);
  });

  tearDownAll(Injector.instance.reset);

  testWidgets('disables checkout without enough coupons.', (tester) async {
    stubBalance(4);

    await pumpPage(tester);

    expect(findCheckOut(tester).onPressed, isNull);
  });

  testWidgets('enables checkout when the coupons cover the price.', (
    tester,
  ) async {
    stubBalance(5);

    await pumpPage(tester);

    expect(findCheckOut(tester).onPressed, isNotNull);
  });

  testWidgets('disables checkout while the coupons load.', (tester) async {
    stubState(const CouponBalanceLoadInProgress());

    await pumpPage(tester);

    expect(findCheckOut(tester).onPressed, isNull);
  });

  testWidgets('shows the error page when the item fails to load.', (
    tester,
  ) async {
    stubBalance(10);
    whenLoadShopItem(item.id).thenThrow(const ShopStorageException());

    await pumpPage(tester);

    expect(find.byType(ErrorPage), findsOneWidget);
  });

  testWidgets('shows a snack bar when the purchase fails.', (tester) async {
    stubBalance(10);
    when(() => buyShopItem(item.id)).thenThrow(const ShopStorageException());

    await pumpPage(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(ShopDetailPage), findsOneWidget);
  });

  testWidgets('plays the unlock audio and closes after the purchase.', (
    tester,
  ) async {
    stubBalance(10);
    when(() => buyShopItem(item.id)).thenAnswer((_) => Future<void>.value());
    final adaAudio = MockAdaAudioBloc();

    await pumpPage(tester, adaAudio: adaAudio);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();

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

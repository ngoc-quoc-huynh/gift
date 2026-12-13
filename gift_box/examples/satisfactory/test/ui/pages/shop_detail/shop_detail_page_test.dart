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
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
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
  final couponBalance = MockCouponBalanceCubit();
  final storage = MockStorage();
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
    ShopItemId id = ShopItemId.coffeeCup,
    AdaAudioBloc? adaAudio,
    HydratedThemeModeCubit? themeMode,
    HydratedLanguageOptionCubit? language,
    MusicTapeBloc? musicTape,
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
                        if (themeMode != null)
                          BlocProvider<HydratedThemeModeCubit>.value(
                            value: themeMode,
                          ),
                        if (language != null)
                          BlocProvider<HydratedLanguageOptionCubit>.value(
                            value: language,
                          ),
                        if (musicTape != null)
                          BlocProvider<MusicTapeBloc>.value(value: musicTape),
                      ],
                      child: ShopDetailPage(id: id),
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

  Future<void> buyFromPage(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();
  }

  void stubPurchase(ShopItemId id) {
    stubBalance(10);
    whenLoadShopItem(id).thenAnswer((_) async => ShopItem(id: id, price: 1));
    when(() => buyShopItem(id)).thenAnswer((_) => Future<void>.value());
  }

  HydratedThemeModeCubit createThemeMode(ThemeMode initialState) {
    final cubit = HydratedThemeModeCubit(
      initialState: initialState,
      storageKey: 'theme_mode',
      values: ThemeMode.values,
    );
    addTearDown(cubit.close);

    return cubit;
  }

  HydratedLanguageOptionCubit createLanguage(LanguageOption initialState) {
    final cubit = HydratedLanguageOptionCubit(
      initialState: initialState,
      storageKey: 'locale',
      values: LanguageOption.values,
    );
    addTearDown(cubit.close);

    return cubit;
  }

  FilledButton findCheckOut(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  setUpAll(() {
    registerFallbackValue(const AdaAudioPlayMainEvent());
    registerFallbackValue(const MusicTapeInitializeEvent());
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

  setUp(() => whenLoadShopItem(item.id).thenAnswer((_) async => item));

  tearDown(() {
    reset(loadShopItem);
    reset(buyShopItem);
    reset(couponBalance);
  });

  tearDownAll(() async {
    HydratedBloc.storage = null;
    await Injector.instance.reset();
  });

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
    await buyFromPage(tester);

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
    await buyFromPage(tester);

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

  testWidgets('enables the dark theme after buying dark mode.', (tester) async {
    stubPurchase(ShopItemId.darkMode);
    final themeMode = createThemeMode(ThemeMode.light);

    await pumpPage(tester, id: ShopItemId.darkMode, themeMode: themeMode);
    await buyFromPage(tester);

    expect(themeMode.state, ThemeMode.dark);
  });

  testWidgets('switches to German after buying the german drive.', (
    tester,
  ) async {
    stubPurchase(ShopItemId.germanDrive);
    final language = createLanguage(LanguageOption.english);

    await pumpPage(tester, id: ShopItemId.germanDrive, language: language);
    await buyFromPage(tester);

    expect(language.state, LanguageOption.german);
  });

  testWidgets('plays the music tape after buying it.', (tester) async {
    stubPurchase(ShopItemId.musicTape);
    final musicTape = MockMusicTapeBloc();

    await pumpPage(tester, id: ShopItemId.musicTape, musicTape: musicTape);
    await buyFromPage(tester);

    verify(
      () => musicTape.add(any(that: isA<MusicTapePlayEvent>())),
    ).called(1);
  });

  testWidgets('reverts every effect after buying the reset.', (tester) async {
    stubPurchase(ShopItemId.reset);
    final themeMode = createThemeMode(ThemeMode.dark);
    final language = createLanguage(LanguageOption.german);
    final musicTape = MockMusicTapeBloc();

    await pumpPage(
      tester,
      id: ShopItemId.reset,
      themeMode: themeMode,
      language: language,
      musicTape: musicTape,
    );
    await buyFromPage(tester);

    expect(themeMode.state, ThemeMode.light);
    expect(language.state, LanguageOption.english);
    verify(
      () => musicTape.add(any(that: isA<MusicTapeStopEvent>())),
    ).called(1);
  });
}

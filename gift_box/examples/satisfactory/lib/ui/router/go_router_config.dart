import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/pages/error/error_page.dart';
import 'package:gift_box_satisfactory/ui/pages/gift/gift_page.dart';
import 'package:gift_box_satisfactory/ui/pages/license/license_page.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/settings_page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop/shop_page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_customizer_destination.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_equipment_destination.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_specials_destination.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/shop_catalog_page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/welcome_overlay_scope.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/shop_detail_page.dart';
import 'package:gift_box_satisfactory/ui/pages/sink/sink_page.dart';
import 'package:gift_box_satisfactory/ui/pages/timer/timer_page.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:gift_box_satisfactory/ui/widgets/ada/ada_overlay.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final class const GoRouterConfig._() {
  static final _shopKey = GlobalKey<NavigatorState>(debugLabel: 'shop');

  static GoRouter build({required bool isGiftOpened}) => GoRouter(
    initialLocation: switch (isGiftOpened) {
      false => '/timer',
      true => '/shop',
    },
    errorBuilder: (_, state) => ErrorPage(url: state.matchedLocation),
    routes: [
      ShellRoute(
        builder: (_, _, child) => BlocProvider<AdaAudioBloc>(
          create: (_) => Injector.instance<AdaAudioBloc>(),
          child: AdaOverlay(child: child),
        ),
        routes: [
          _timerRoute,
          GoRoute(
            name: AppRoute.sink(),
            path: '/sink',
            builder: (_, _) => const SinkPage(),
          ),
          _shopRoute,
          GoRoute(
            name: AppRoute.settings(),
            path: '/settings',
            builder: (_, _) => const SettingsPage(),
          ),
          GoRoute(
            name: AppRoute.license(),
            path: '/license',
            builder: (_, _) => const CustomLicensePage(),
          ),
        ],
      ),
    ],
  );

  static final _shopRoute = ShellRoute(
    builder: (_, _, child) => WelcomeOverlayScope(child: child),
    routes: [
      GoRoute(
        name: AppRoute.shop(),
        path: '/shop',
        builder: (_, _) => const ShopPage(),
        routes: [
          ShellRoute(
            navigatorKey: _shopKey,
            builder: (_, _, child) => MultiBlocProvider(
              providers: [
                BlocProvider<CouponBalanceCubit>(
                  create: (_) =>
                      Injector.instance<CouponBalanceCubit>()
                        ..watch().unawaited(),
                ),
                BlocProvider<PurchasedItemsCubit>(
                  create: (_) =>
                      Injector.instance<PurchasedItemsCubit>()
                        ..watch().unawaited(),
                ),
              ],
              child: child,
            ),
            routes: [
              StatefulShellRoute.indexedStack(
                builder: (_, _, navigationShell) =>
                    ShopCatalogPage(navigationShell: navigationShell),
                branches: [
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        name: AppRoute.shopSpecials(),
                        path: 'specials',
                        builder: (_, _) => const ShopSpecialsDestination(),
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        name: AppRoute.shopCustomizer(),
                        path: 'customizer',
                        builder: (_, _) => const ShopCustomizerDestination(),
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        name: AppRoute.shopEquipment(),
                        path: 'equipment',
                        builder: (_, _) => const ShopEquipmentDestination(),
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                name: AppRoute.shopItem(),
                path: 'item/:id',
                builder: buildShopDetailPage,
              ),
            ],
          ),
        ],
      ),
    ],
  );

  static final _timerRoute = GoRoute(
    name: AppRoute.timer(),
    path: '/timer',
    builder: (_, _) => const TimerPage(),
    routes: [
      GoRoute(
        name: AppRoute.gift(),
        path: 'gift',
        pageBuilder: buildGiftPage,
      ),
    ],
  );

  @visibleForTesting
  static Page<void> buildGiftPage(BuildContext _, GoRouterState state) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: Durations.short4,
        reverseTransitionDuration: Durations.short4,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        child: GiftPage(
          photo: switch (state.extra) {
            final String photo => photo,
            _ => null,
          },
        ),
      );

  @visibleForTesting
  static Widget buildShopDetailPage(BuildContext _, GoRouterState state) =>
      switch (ShopItem.tryById(state.pathParameters['id']!)) {
        final ShopItem item => ShopDetailPage(item: item),
        null => ErrorPage(url: state.matchedLocation),
      };
}

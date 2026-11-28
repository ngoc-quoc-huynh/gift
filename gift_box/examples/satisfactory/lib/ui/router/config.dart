import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/value_cubit.dart';
import 'package:gift_box_satisfactory/ui/pages/error/page.dart';
import 'package:gift_box_satisfactory/ui/pages/gift/page.dart';
import 'package:gift_box_satisfactory/ui/pages/license/page.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop/page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/customizer.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/equipment.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/specials.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/page.dart';
import 'package:gift_box_satisfactory/ui/pages/sink/page.dart';
import 'package:gift_box_satisfactory/ui/pages/timer/page.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';
import 'package:gift_box_satisfactory/ui/widgets/ada/overlay.dart';
import 'package:go_router/go_router.dart';

final class GoRouterConfig {
  const GoRouterConfig._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );

  static final _shopKey = GlobalKey<NavigatorState>(debugLabel: 'shop');

  static GoRouter build({required bool hasOpenedGift}) => GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: switch (hasOpenedGift) {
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
            builder: (_, _) => BlocProvider<SettingsCubit>(
              create: (_) => Injector.instance<SettingsCubit>(),
              child: const SettingsPage(),
            ),
          ),
          GoRoute(
            name: AppRoute.license(),
            path: '/license',
            builder: (_, _) => BlocProvider<SettingsCubit>(
              create: (_) => Injector.instance<SettingsCubit>(),
              child: const CustomLicensePage(),
            ),
          ),
        ],
      ),
    ],
  );

  static final _shopRoute = ShellRoute(
    builder: (_, _, child) => BlocProvider<WelcomeOverlayCubit>(
      create: (_) => WelcomeOverlayCubit(false),
      child: child,
    ),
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
                BlocProvider<HydratedIntCubit>(
                  create: (_) => HydratedIntCubit(
                    initialState: 10,
                    storageKey: 'coupon_amount',
                  ),
                ),
                BlocProvider<ShopItemMetasCubit>(
                  create: (_) {
                    final cubit = Injector.instance<ShopItemMetasCubit>();
                    unawaited(cubit.watch());

                    return cubit;
                  },
                ),
              ],
              child: child,
            ),
            routes: [
              StatefulShellRoute(
                builder: (_, _, child) => child,
                navigatorContainerBuilder: (_, navigationShell, children) =>
                    ShopCatalogPage(
                      navigationShell: navigationShell,
                      children: children,
                    ),
                branches: [
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        name: AppRoute.shopSpecials(),
                        path: 'specials',
                        builder: (_, _) => const ShopSpecialsDestination(),
                        routes: [
                          GoRoute(
                            parentNavigatorKey: _shopKey,
                            name: AppRoute.shopSpecialsDetail(),
                            path: ':id',
                            builder: (_, state) => ShopDetailPage(
                              id: state.pathParameters['id']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        name: AppRoute.shopCustomizer(),
                        path: 'customizer',
                        builder: (_, _) => const ShopCustomizerDestination(),
                        routes: [
                          GoRoute(
                            parentNavigatorKey: _shopKey,
                            name: AppRoute.shopCustomizerDetail(),
                            path: ':id',
                            builder: (_, state) => ShopDetailPage(
                              id: state.pathParameters['id']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        name: AppRoute.shopEquipment(),
                        path: 'equipment',
                        builder: (_, _) => const ShopEquipmentDestination(),
                        routes: [
                          GoRoute(
                            parentNavigatorKey: _shopKey,
                            name: AppRoute.shopEquipmentDetail(),
                            path: ':id',
                            builder: (_, state) => ShopDetailPage(
                              id: state.pathParameters['id']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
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
        builder: (_, _) => const GiftPage(),
      ),
    ],
  );
}

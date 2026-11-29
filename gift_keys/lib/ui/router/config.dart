import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/pages/add_key/add_key_page.dart';
import 'package:gift_keys/ui/pages/edit_key/edit_key_page.dart';
import 'package:gift_keys/ui/pages/error/error_page.dart';
import 'package:gift_keys/ui/pages/key/key_page.dart';
import 'package:gift_keys/ui/pages/key/key_page_builder.dart';
import 'package:gift_keys/ui/pages/key/key_page_provider.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_page.dart';
import 'package:gift_keys/ui/pages/license/license_page.dart';
import 'package:gift_keys/ui/pages/settings/settings_page.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

final class const GoRouterConfig._() {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );

  static final routes = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/keys',
    errorBuilder: (_, state) => ErrorPage(url: state.matchedLocation),
    routes: [
      ShellRoute(
        builder: (_, _, child) => BlocProvider<KeyMetasCubit>(
          create: (_) {
            final cubit = Injector.instance<KeyMetasCubit>();
            unawaited(cubit.watch());

            return cubit;
          },
          child: child,
        ),
        routes: [
          GoRoute(
            name: Route.keysPage.name,
            path: '/keys',
            builder: (_, _) => const KeyMetasPage(),
            routes: [
              GoRoute(
                name: Route.addKeyPage.name,
                path: 'new',
                builder: (_, _) => const AddKeyPage(),
              ),
              ShellRoute(
                builder: (_, state, child) => KeyPageProvider(
                  id: int.parse(state.pathParameters['id']!),
                  child: child,
                ),
                routes: [
                  GoRoute(
                    name: Route.keyPage.name,
                    path: ':id',
                    builder: (context, state) => KeyPageBuilder(
                      builder: (keyWithImage) =>
                          KeyPage(giftKey: keyWithImage.giftKey),
                    ),
                    routes: [
                      GoRoute(
                        name: Route.editKeyPage.name,
                        path: 'edit',
                        builder: (_, state) => KeyPageBuilder(
                          builder: (keyWithImage) => EditKeyPage(
                            giftKey: keyWithImage.giftKey,
                            image: keyWithImage.image,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            name: Route.licensePage.name,
            path: '/license',
            builder: (_, _) => BlocProvider<SettingsCubit>(
              create: (_) => Injector.instance<SettingsCubit>(),
              child: const CustomLicensePage(),
            ),
          ),
          GoRoute(
            name: Route.settingsPage.name,
            path: '/settings',
            builder: (_, _) => BlocProvider<SettingsCubit>(
              create: (_) => Injector.instance<SettingsCubit>(),
              child: const SettingsPage(),
            ),
          ),
        ],
      ),
    ],
  );
}

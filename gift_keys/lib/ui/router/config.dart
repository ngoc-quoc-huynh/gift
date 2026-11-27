import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/settings_cubit.dart';
import 'package:gift_keys/ui/pages/add_key/page.dart';
import 'package:gift_keys/ui/pages/edit_key/page.dart';
import 'package:gift_keys/ui/pages/error/page.dart';
import 'package:gift_keys/ui/pages/key/page.dart';
import 'package:gift_keys/ui/pages/key_metas/page.dart';
import 'package:gift_keys/ui/pages/license/page.dart';
import 'package:gift_keys/ui/pages/settings/page.dart';
import 'package:gift_keys/ui/router/routes.dart';
import 'package:gift_keys/ui/widgets/key/builder.dart';
import 'package:gift_keys/ui/widgets/key/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final class GoRouterConfig {
  const GoRouterConfig._();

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
            name: Routes.keysPage(),
            path: '/keys',
            builder: (_, _) => const KeyMetasPage(),
            routes: [
              GoRoute(
                name: Routes.addKeyPage(),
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
                    name: Routes.keyPage(),
                    path: ':id',
                    builder: (context, state) => KeyPageBuilder(
                      builder: (giftKey) => KeyPage(giftKey: giftKey),
                    ),
                    routes: [
                      GoRoute(
                        name: Routes.editKeyPage(),
                        path: 'edit',
                        builder: (_, state) => KeyPageBuilder(
                          builder: (giftKey) => EditKeyPage(giftKey: giftKey),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            name: Routes.licensePage(),
            path: '/license',
            builder: (_, _) => BlocProvider<SettingsCubit>(
              create: (_) => Injector.instance<SettingsCubit>(),
              child: const CustomLicensePage(),
            ),
          ),
          GoRoute(
            name: Routes.settingsPage(),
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

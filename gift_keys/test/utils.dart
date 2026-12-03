import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/ui/pages/key/key_page.dart';
import 'package:gift_keys/ui/pages/key/key_page_builder.dart';
import 'package:gift_keys/ui/pages/key/key_page_provider.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

/// An app with one empty page that calls [onReady] with its context.
class const TestGoRouter({
  required final void Function(BuildContext) onReady,
  super.key,
}) extends StatefulWidget {
  @override
  State<TestGoRouter> createState() => _TestGoRouterState();
}

class _TestGoRouterState extends State<TestGoRouter> {
  late final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => widget.onReady(context),
          );

          return const Scaffold();
        },
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: CustomTheme.lightTheme,
      routerConfig: _router,
    );
  }
}

/// Adds an image that never finishes loading, so it stays in [imageCache].
void addPendingImage() {
  imageCache.putIfAbsent(
    Object(),
    () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
  );
  addTearDown(imageCache.clear);
}

/// Mirrors the key routes in `router/go_router_config.dart`, opened at the key page
/// above a key list that shows 'Keys'.
GoRouter keyRouter({
  required int id,
  required Widget Function(GiftKeyWithImage) editPage,
}) {
  final router = GoRouter(
    initialLocation: '/keys/$id',
    routes: [
      GoRoute(
        path: '/keys',
        builder: (_, _) => const Scaffold(body: Text('Keys')),
        routes: [
          ShellRoute(
            builder: (_, state, child) => KeyPageProvider(
              id: int.parse(state.pathParameters['id']!),
              child: child,
            ),
            routes: [
              GoRoute(
                name: Route.keyPage.name,
                path: r':id(\d+)',
                builder: (_, _) => KeyPageBuilder(
                  builder: (keyWithImage) =>
                      KeyPage(keyWithImage: keyWithImage),
                ),
                routes: [
                  GoRoute(
                    name: Route.editKeyPage.name,
                    path: 'edit',
                    builder: (_, _) => KeyPageBuilder(builder: editPage),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  return router;
}

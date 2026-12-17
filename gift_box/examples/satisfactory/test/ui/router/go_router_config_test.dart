import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/error/error_page.dart';
import 'package:gift_box_satisfactory/ui/router/go_router_config.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the error page for an unknown shop item.', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/unknown',
      routes: [
        GoRoute(path: '/:id', builder: GoRouterConfig.buildShopDetailPage),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TranslationProvider(child: MaterialApp.router(routerConfig: router)),
    );

    expect(find.byType(ErrorPage), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/error/error_page.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

void main() {
  Future<void> pumpErrorPage(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/unknown',
      routes: [
        GoRoute(path: '/unknown', builder: (_, _) => const ErrorPage()),
        GoRoute(
          name: Route.keysPage.name,
          path: '/keys',
          builder: (_, _) => const Text('keys'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TranslationProvider(child: MaterialApp.router(routerConfig: router)),
    );
  }

  testWidgets('shows that the page was not found.', (tester) async {
    await pumpErrorPage(tester);

    expect(find.text('Page not found!'), findsOneWidget);
    expect(find.text('This page could not be found.'), findsOneWidget);
  });

  testWidgets('goes to the key list on back.', (tester) async {
    await pumpErrorPage(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('keys'), findsOneWidget);
    expect(find.byType(ErrorPage), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

void main() {
  group('screenWidth', () {
    testWidgets('returns the width of the media query size.', (tester) async {
      late double screenWidth;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(100, 200)),
          child: Builder(
            builder: (context) {
              screenWidth = context.screenWidth;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(screenWidth, 100);
    });
  });

  /// Taps a button on page A that runs [action], then settles.
  Future<void> navigate(
    WidgetTester tester,
    void Function(BuildContext) action,
  ) async {
    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        GoRoute(
          path: '/a',
          name: _Routes.pageA.name,
          builder: (context, _) => Scaffold(
            appBar: AppBar(title: const Text('A')),
            floatingActionButton: FloatingActionButton(
              onPressed: () => action(context),
            ),
          ),
        ),
        GoRoute(
          path: '/b',
          name: _Routes.pageB.name,
          builder: (_, _) => Scaffold(appBar: AppBar(title: const Text('B'))),
        ),
        GoRoute(
          path: '/:id',
          name: _Routes.pageC.name,
          builder: (_, state) => Scaffold(
            appBar: AppBar(title: Text(state.pathParameters['id']!)),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  group('goRoute', () {
    testWidgets('replaces the page without pathParameters.', (tester) async {
      await navigate(tester, (context) => context.goRoute(_Routes.pageB));

      expect(find.backButton(), findsNothing);
      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('replaces the page with pathParameters.', (tester) async {
      await navigate(
        tester,
        (context) =>
            context.goRoute(_Routes.pageC, pathParameters: {'id': '1'}),
      );

      expect(find.backButton(), findsNothing);
      expect(find.text('1'), findsOneWidget);
    });
  });

  group('pushRoute', () {
    testWidgets('pushes the page above the current one.', (tester) async {
      await navigate(tester, (context) => context.pushRoute(_Routes.pageB));

      expect(find.backButton(), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
    });
  });
}

final class const _Routes._() {
  static const pageA = Route('page-a');
  static const pageB = Route('page-b');
  static const pageC = Route('page-c');
}

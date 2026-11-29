import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

void main() {
  group('colorScheme', () {
    testWidgets(
      'returns correctly.',
      (tester) => tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            expect(context.colorScheme, ColorScheme.of(context));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  group('dialogTheme', () {
    testWidgets(
      'returns correctly.',
      (tester) => tester.pumpWidget(
        MaterialApp(
          builder: (context, _) {
            expect(context.dialogTheme, DialogTheme.of(context));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  group('theme', () {
    testWidgets(
      'returns correctly.',
      (tester) => tester.pumpWidget(
        MaterialApp(
          builder: (context, _) {
            expect(context.theme, Theme.of(context));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  group('textTheme', () {
    testWidgets(
      'returns correctly.',
      (tester) => tester.pumpWidget(
        MaterialApp(
          builder: (context, _) {
            expect(context.textTheme, TextTheme.of(context));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  group('screenWidth', () {
    testWidgets('returns correctly.', (WidgetTester tester) async {
      const size = Size(100, 200);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: size),
          child: Builder(
            builder: (context) {
              expect(context.screenWidth, size.width);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });
  });

  group('goRoute', () {
    testWidgets('navigates correctly without pathParameters.', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _App((context) => context.goRoute(_Routes.pageB)),
      );

      expect(find.text('A'), findsOneWidget);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.backButton(), findsNothing);
      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('navigates correctly with pathParameters.', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _App(
          (context) =>
              context.goRoute(_Routes.pageC, pathParameters: {'id': '1'}),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.backButton(), findsNothing);
      expect(find.text('1'), findsOneWidget);
    });
  });

  group('pushRoute', () {
    testWidgets('navigates correctly.', (WidgetTester tester) async {
      await tester.pumpWidget(
        _App((context) => context.pushRoute(_Routes.pageB)),
      );

      expect(find.text('A'), findsOneWidget);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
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

class const _App(final void Function(BuildContext) onPressed)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: GoRouter(
        initialLocation: '/a',
        routes: [
          GoRoute(
            path: '/a',
            name: _Routes.pageA.name,
            builder: (context, _) => Scaffold(
              appBar: AppBar(title: const Text('A')),
              floatingActionButton: FloatingActionButton(
                onPressed: () => onPressed.call(context),
              ),
            ),
          ),
          GoRoute(
            path: '/b',
            name: _Routes.pageB.name,
            builder: (_, state) =>
                Scaffold(appBar: AppBar(title: const Text('B'))),
          ),
          GoRoute(
            path: '/:id',
            name: _Routes.pageC.name,
            builder: (_, state) => Scaffold(
              appBar: AppBar(title: Text(state.pathParameters['id']!)),
            ),
          ),
        ],
      ),
    );
  }
}

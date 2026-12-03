import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/error/error_page.dart';
import 'package:gift_keys/ui/pages/key/key_page_builder.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_page.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_provider.dart';
import 'package:gift_keys/ui/router/go_router_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  Future<void> pumpLocation(WidgetTester tester, String location) async {
    GoRouterConfig.routes.go(location);
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(routerConfig: GoRouterConfig.routes),
      ),
    );
    await tester.pump();
  }

  for (final location in ['/unknown', '/keys/abc']) {
    testWidgets('shows the error page for $location.', (tester) async {
      await pumpLocation(tester, location);

      expect(find.byType(ErrorPage), findsOneWidget);
    });
  }

  testWidgets('closes the app on back from the error page.', (tester) async {
    final methods = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        methods.add(call.method);

        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpLocation(tester, '/unknown');

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(methods, contains('SystemNavigator.pop'));
  });

  void registerKeyMetasCubit() {
    final keyMetasCubit = MockKeyMetasCubit();
    whenListen(
      keyMetasCubit,
      const Stream<KeyMetasState>.empty(),
      initialState: const KeyMetasLoadInProgress(),
    );
    when(keyMetasCubit.watch).thenAnswer((_) => Future<void>.value());
    Injector.instance.registerFactory<KeyMetasCubit>(() => keyMetasCubit);
    addTearDown(Injector.instance.reset);
  }

  testWidgets('provides the key list on the keys page.', (tester) async {
    registerKeyMetasCubit();

    await pumpLocation(tester, '/keys');

    expect(
      find.descendant(
        of: find.byType(KeyMetasProvider),
        matching: find.byType(KeyMetasPage),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows the key page for a numeric id.', (tester) async {
    registerKeyMetasCubit();
    final keyCubit = MockKeyCubit();
    whenListen(
      keyCubit,
      const Stream<KeyState>.empty(),
      initialState: const KeyLoadInProgress(),
    );
    when(() => keyCubit.load(1)).thenAnswer((_) => Future<void>.value());
    Injector.instance.registerFactory<KeyCubit>(() => keyCubit);

    await pumpLocation(tester, '/keys/1');

    expect(find.byType(KeyPageBuilder), findsOneWidget);
  });
}

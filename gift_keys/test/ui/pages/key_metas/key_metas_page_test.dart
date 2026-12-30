import 'dart:async';
import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key_metas/item/key_metas_item.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_add_button.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_error_view.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;

import '../../../mocks.dart';

void main() {
  final fileSystem = MemoryFileSystem.test();
  // A 1x1 PNG, so precaching the images succeeds.
  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==',
  );
  late MockKeyMetasCubit cubit;
  late StreamController<KeyMetasState> states;

  setUp(() {
    cubit = MockKeyMetasCubit();
    states = StreamController();
  });

  tearDown(() => states.close());

  GiftKeyMetaWithImage metaWithImage(int id, {String name = 'Name'}) =>
      GiftKeyMetaWithImage(
        meta: GiftKeyMeta(id: id, name: name, birthday: DateTime(2025)),
        image: fileSystem.file('$id.png')..writeAsBytesSync(png),
      );

  Future<void> pump(WidgetTester tester, KeyMetasState initialState) async {
    whenListen(cubit, states.stream, initialState: initialState);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const KeyMetasPage()),
        GoRoute(
          name: Route.addKeyPage.name,
          path: '/new',
          builder: (_, _) => const Text('New key'),
        ),
        GoRoute(
          name: Route.keyPage.name,
          path: '/keys/:id',
          builder: (_, state) => Text('Key ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<KeyMetasCubit>.value(
          value: cubit,
          child: MaterialApp.router(
            theme: CustomTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      ),
    );
  }

  testWidgets('tapping Add opens the new key page.', (tester) async {
    await pump(tester, const KeyMetasLoadOnSuccess([]));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('New key'), findsOneWidget);
  });

  testWidgets('tapping a key opens its saved id.', (tester) async {
    await pump(tester, KeyMetasLoadOnSuccess([metaWithImage(42)]));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(KeyMetasItem));
    await tester.pumpAndSettle();
    expect(find.text('Key 42'), findsOneWidget);
  });

  /// The index of the item the carousel shows.
  double shownItem(WidgetTester tester) {
    final carousel = find.byType(CarouselView);
    final offset = tester.widget<CarouselView>(carousel).controller!.offset;

    return offset / tester.getSize(carousel).width;
  }

  testWidgets('shows a loading indicator while loading.', (tester) async {
    await pump(tester, const KeyMetasLoadInProgress());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error view on failure.', (tester) async {
    await pump(tester, const KeyMetasLoadOnFailure());

    expect(find.byType(KeyMetasErrorView), findsOneWidget);
  });

  testWidgets('shows the add button first without keys.', (tester) async {
    await pump(tester, const KeyMetasLoadOnSuccess([]));

    expect(find.byType(KeyMetasAddButton), findsOneWidget);
    expect(shownItem(tester), 0);
  });

  testWidgets('shows the first key with keys.', (tester) async {
    await pump(tester, KeyMetasLoadOnSuccess([metaWithImage(1)]));

    expect(find.byType(KeyMetasItem, skipOffstage: false), findsOneWidget);
    expect(shownItem(tester), 1);
  });

  testWidgets('only warms nearby key photos as the carousel moves.', (
    tester,
  ) async {
    final keys = List.generate(100, (i) => metaWithImage(i + 100));
    bool requested(int index) =>
        imageCache.statusForKey(FileImage(keys[index].image)).tracked;

    await pump(tester, KeyMetasLoadOnSuccess(keys));

    expect(requested(0), isTrue);
    expect(requested(1), isTrue);
    for (var index = 2; index < keys.length; index++) {
      expect(requested(index), isFalse, reason: 'Unexpected photo $index');
    }

    final carousel = find.byType(CarouselView);
    await tester.drag(carousel, Offset(-tester.getSize(carousel).width, 0));
    await tester.pumpAndSettle();

    expect(shownItem(tester), 2);
    expect(requested(2), isTrue);
    for (var index = 3; index < keys.length; index++) {
      expect(requested(index), isFalse, reason: 'Unexpected photo $index');
    }
  });

  testWidgets('scrolls to an added key.', (tester) async {
    await pump(tester, const KeyMetasLoadOnSuccess([]));

    states.add(KeyMetasLoadOnSuccess([metaWithImage(1)]));
    await tester.pumpAndSettle();

    expect(shownItem(tester), 1);
  });

  testWidgets('scrolls to a changed key.', (tester) async {
    final first = metaWithImage(1);
    await pump(tester, KeyMetasLoadOnSuccess([first, metaWithImage(2)]));

    states.add(KeyMetasLoadOnSuccess([first, metaWithImage(2, name: 'New')]));
    await tester.pumpAndSettle();

    expect(shownItem(tester), 2);
  });

  testWidgets('does not scroll when a key is deleted.', (tester) async {
    final first = metaWithImage(1);
    final third = metaWithImage(3);
    await pump(tester, KeyMetasLoadOnSuccess([first, metaWithImage(2), third]));

    states.add(KeyMetasLoadOnSuccess([first, third]));
    await tester.pumpAndSettle();

    expect(shownItem(tester), 1);
  });
}

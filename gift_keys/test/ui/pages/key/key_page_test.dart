import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key/key_page.dart';
import 'package:gift_keys/ui/pages/key/key_page_builder.dart';
import 'package:gift_keys/ui/pages/key/key_page_provider.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  const id = 1;
  const aid = 'F000000001';
  const password = '1234';
  final image = MemoryFileSystem().file('1.webp')..createSync();
  final giftKey = GiftKey(
    id: id,
    name: 'Name',
    birthday: DateTime(2025),
    aid: aid,
    password: password,
  );
  final keyWithImage = GiftKeyWithImage(giftKey: giftKey, image: image);

  late MockKeyCubit keyCubit;
  late MockKeyFormCubit keyFormCubit;
  late MockNfcDiscoveryBloc nfcDiscoveryBloc;
  late MockNfcStatusCubit nfcStatusCubit;
  late StreamController<KeyState> keyStates;
  late StreamController<KeyFormState> keyFormStates;
  late StreamController<NfcDiscoveryState> nfcDiscoveryStates;

  setUpAll(() => registerFallbackValue(const NfcDiscoveryPauseEvent()));

  setUp(() {
    keyCubit = MockKeyCubit();
    keyFormCubit = MockKeyFormCubit();
    nfcDiscoveryBloc = MockNfcDiscoveryBloc();
    nfcStatusCubit = MockNfcStatusCubit();
    keyStates = StreamController();
    keyFormStates = StreamController();
    nfcDiscoveryStates = StreamController();

    whenListen(
      keyCubit,
      keyStates.stream,
      initialState: KeyLoadOnSuccess(keyWithImage),
    );
    when(() => keyCubit.load(id)).thenAnswer((_) => Future<void>.value());
    whenListen(
      keyFormCubit,
      keyFormStates.stream,
      initialState: const KeyFormInitial(),
    );
    when(() => keyFormCubit.delete(id)).thenAnswer((_) => Future<void>.value());
    whenListen(
      nfcDiscoveryBloc,
      nfcDiscoveryStates.stream,
      initialState: const NfcDiscoveryLoadInProgress(),
    );
    whenListen(
      nfcStatusCubit,
      const Stream<NfcStatusState>.empty(),
      initialState: const NfcStatusLoadOnSuccess(isEnabled: true),
    );
    when(nfcStatusCubit.check).thenAnswer((_) => Future<void>.value());

    Injector.instance
      ..registerFactory<KeyCubit>(() => keyCubit)
      ..registerFactory<KeyFormCubit>(() => keyFormCubit)
      ..registerFactory<NfcDiscoveryBloc>(() => nfcDiscoveryBloc)
      ..registerFactory<NfcStatusCubit>(() => nfcStatusCubit);
  });

  tearDown(() async {
    // A close only completes once a listener got the done event.
    unawaited(keyStates.close());
    unawaited(keyFormStates.close());
    unawaited(nfcDiscoveryStates.close());
    await Injector.instance.reset();
  });

  Future<GoRouter> pumpKeyPage(WidgetTester tester) async {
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
                  path: ':id',
                  builder: (_, _) => KeyPageBuilder(
                    builder: (keyWithImage) =>
                        KeyPage(keyWithImage: keyWithImage),
                  ),
                  routes: [
                    GoRoute(
                      name: Route.editKeyPage.name,
                      path: 'edit',
                      builder: (_, _) => const Scaffold(body: Text('Edit')),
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

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(
          theme: CustomTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    return router;
  }

  List<NfcDiscoveryEvent> addedEvents() => verify(
    () => nfcDiscoveryBloc.add(captureAny()),
  ).captured.cast<NfcDiscoveryEvent>();

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_vert_outlined));
    await tester.pumpAndSettle();
  }

  group('Back', () {
    testWidgets('the app bar back button returns to the key list.', (
      tester,
    ) async {
      await pumpKeyPage(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Keys'), findsOneWidget);
    });

    testWidgets('the app bar back button stays while a key is deleted.', (
      tester,
    ) async {
      await pumpKeyPage(tester);
      keyFormStates.add(const KeyFormLoadInProgress());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(KeyPage), findsOneWidget);
    });

    testWidgets('system back stays while a key is deleted.', (tester) async {
      await pumpKeyPage(tester);
      keyFormStates.add(const KeyFormLoadInProgress());
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(KeyPage), findsOneWidget);
    });

    testWidgets('system back returns while the key loads.', (tester) async {
      whenListen(
        keyCubit,
        keyStates.stream,
        initialState: const KeyLoadInProgress(),
      );
      await pumpKeyPage(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Keys'), findsOneWidget);
    });

    testWidgets('system back returns when the key failed to load.', (
      tester,
    ) async {
      whenListen(
        keyCubit,
        keyStates.stream,
        initialState: const KeyLoadOnFailure(),
      );
      await pumpKeyPage(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Keys'), findsOneWidget);
    });

    testWidgets('a failed key shows an error with a back button.', (
      tester,
    ) async {
      whenListen(
        keyCubit,
        keyStates.stream,
        initialState: const KeyLoadOnFailure(),
      );
      await pumpKeyPage(tester);

      expect(find.text(t.general.error), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Keys'), findsOneWidget);
    });
  });

  group('Discovery', () {
    testWidgets('starts once the key is loaded.', (tester) async {
      whenListen(
        keyCubit,
        keyStates.stream,
        initialState: const KeyLoadInProgress(),
      );
      await pumpKeyPage(tester);
      verifyNever(() => nfcDiscoveryBloc.add(any()));

      keyStates.add(KeyLoadOnSuccess(keyWithImage));
      await tester.pumpAndSettle();

      expect(addedEvents(), [
        isA<NfcDiscoveryInitializeEvent>()
            .having((e) => e.aid, 'aid', aid)
            .having((e) => e.password, 'password', password),
      ]);
    });

    testWidgets('restarts only when the AID or the PIN changes.', (
      tester,
    ) async {
      whenListen(
        keyCubit,
        keyStates.stream,
        initialState: const KeyLoadInProgress(),
      );
      await pumpKeyPage(tester);
      keyStates.add(KeyLoadOnSuccess(keyWithImage));
      await tester.pumpAndSettle();
      clearInteractions(nfcDiscoveryBloc);

      keyStates.add(
        KeyLoadOnSuccess(
          GiftKeyWithImage(
            giftKey: GiftKey(
              id: id,
              name: 'New name',
              birthday: DateTime(2025),
              aid: aid,
              password: password,
            ),
            image: image,
          ),
        ),
      );
      await tester.pumpAndSettle();
      verifyNever(() => nfcDiscoveryBloc.add(any()));

      keyStates.add(
        KeyLoadOnSuccess(
          GiftKeyWithImage(
            giftKey: GiftKey(
              id: id,
              name: 'Name',
              birthday: DateTime(2025),
              aid: 'F000000002',
              password: password,
            ),
            image: image,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(addedEvents(), [
        isA<NfcDiscoveryInitializeEvent>().having(
          (e) => e.aid,
          'aid',
          'F000000002',
        ),
      ]);
    });

    testWidgets('shows an error snack bar if NFC fails.', (tester) async {
      await pumpKeyPage(tester);

      nfcDiscoveryStates.add(const NfcDiscoveryLoadOnFailure());
      await tester.pumpAndSettle();

      expect(find.text(t.general.error), findsOneWidget);
    });

    testWidgets('asks to hold still when the connection is lost.', (
      tester,
    ) async {
      await pumpKeyPage(tester);

      nfcDiscoveryStates.add(const NfcDiscoveryConnectInterrupted());
      await tester.pumpAndSettle();

      expect(find.text(t.pages.key.nfcInterrupted), findsOneWidget);
    });
  });

  group('Menu', () {
    testWidgets('has a tooltip.', (tester) async {
      await pumpKeyPage(tester);
      final context = tester.element(find.byType(KeyPage));

      expect(
        find.byTooltip(MaterialLocalizations.of(context).showMenuTooltip),
        findsOneWidget,
      );
    });

    testWidgets('edit pauses discovery and opens the edit page.', (
      tester,
    ) async {
      await pumpKeyPage(tester);
      await openMenu(tester);

      await tester.tap(find.text(t.pages.key.edit));
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(addedEvents().last, isA<NfcDiscoveryPauseEvent>());
    });

    testWidgets('is disabled while a key is deleted.', (tester) async {
      await pumpKeyPage(tester);
      keyFormStates.add(const KeyFormLoadInProgress());
      await tester.pumpAndSettle();
      await openMenu(tester);

      final items = tester.widgetList<MenuItemButton>(
        find.byType(MenuItemButton),
      );
      expect(items.map((item) => item.onPressed), everyElement(isNull));
    });
  });

  group('Delete', () {
    Future<void> openDeleteDialog(WidgetTester tester) async {
      await openMenu(tester);
      await tester.tap(find.text(t.pages.key.delete));
      await tester.pumpAndSettle();
    }

    testWidgets('the dialog pauses discovery and cancel resumes it.', (
      tester,
    ) async {
      await pumpKeyPage(tester);
      await openDeleteDialog(tester);
      expect(find.text(t.pages.key.deleteDialog.title), findsOneWidget);
      expect(addedEvents().last, isA<NfcDiscoveryPauseEvent>());

      await tester.tap(find.text(t.general.cancel));
      await tester.pumpAndSettle();

      expect(addedEvents().last, isA<NfcDiscoveryResumeEvent>());
      verifyNever(() => keyFormCubit.delete(any()));
    });

    testWidgets('confirm deletes the key.', (tester) async {
      await pumpKeyPage(tester);
      await openDeleteDialog(tester);

      await tester.tap(find.text(t.general.ok));
      await tester.pumpAndSettle();

      expect(verify(() => keyFormCubit.delete(id)).callCount, 1);
    });

    testWidgets(
      'success shows a snack bar, evicts the image and returns to the list.',
      (tester) async {
        imageCache.putIfAbsent(
          FileImage(image),
          () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
        );
        await pumpKeyPage(tester);

        keyFormStates.add(const KeyFormDeleteOnSuccess());
        await tester.pumpAndSettle();

        expect(find.text('Keys'), findsOneWidget);
        expect(find.text(t.pages.key.deleteSuccess), findsOneWidget);
        expect(imageCache.containsKey(FileImage(image)), isFalse);
      },
    );

    testWidgets('failure shows an error and resumes discovery.', (
      tester,
    ) async {
      await pumpKeyPage(tester);

      keyFormStates.add(const KeyFormLoadOnFailure());
      await tester.pumpAndSettle();

      expect(find.text(t.general.error), findsOneWidget);
      expect(addedEvents().last, isA<NfcDiscoveryResumeEvent>());
    });
  });
}

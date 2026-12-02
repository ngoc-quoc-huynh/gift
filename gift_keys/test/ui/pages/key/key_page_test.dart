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
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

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

  Future<void> pumpKeyPage(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(
          theme: CustomTheme.lightTheme,
          routerConfig: keyRouter(
            id: id,
            editPage: (_) => const Scaffold(body: Text('Edit')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<NfcDiscoveryEvent> addedEvents() => verify(
    () => nfcDiscoveryBloc.add(captureAny()),
  ).captured.cast<NfcDiscoveryEvent>();

  KeyLoadOnSuccess loaded({
    String name = 'Name',
    String aid = aid,
    String password = password,
  }) => KeyLoadOnSuccess(
    GiftKeyWithImage(
      giftKey: GiftKey(
        id: id,
        name: name,
        birthday: DateTime(2025),
        aid: aid,
        password: password,
      ),
      image: image,
    ),
  );

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_vert_outlined));
    await tester.pumpAndSettle();
  }

  group('back', () {
    testWidgets('returns to the key list on app bar back.', (tester) async {
      await pumpKeyPage(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Keys'), findsOneWidget);
    });

    testWidgets('stays on app bar back while a key is deleted.', (
      tester,
    ) async {
      await pumpKeyPage(tester);
      keyFormStates.add(const KeyFormLoadInProgress());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(KeyPage), findsOneWidget);
    });

    testWidgets('stays on system back while a key is deleted.', (tester) async {
      await pumpKeyPage(tester);
      keyFormStates.add(const KeyFormLoadInProgress());
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(KeyPage), findsOneWidget);
    });

    testWidgets('returns to the key list on system back while the key loads.', (
      tester,
    ) async {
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

    testWidgets(
      'shows an error and returns to the key list on system back when the key '
      'failed to load.',
      (tester) async {
        whenListen(
          keyCubit,
          keyStates.stream,
          initialState: const KeyLoadOnFailure(),
        );
        await pumpKeyPage(tester);
        expect(find.text(t.general.error), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.text('Keys'), findsOneWidget);
      },
    );
  });

  group('discovery', () {
    testWidgets('starts once the key is loaded.', (tester) async {
      whenListen(
        keyCubit,
        keyStates.stream,
        initialState: const KeyLoadInProgress(),
      );
      await pumpKeyPage(tester);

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
      await pumpKeyPage(tester);

      keyStates.add(loaded(name: 'New name'));
      await tester.pumpAndSettle();
      keyStates.add(loaded(aid: 'F000000002'));
      await tester.pumpAndSettle();
      expect(addedEvents(), [
        isA<NfcDiscoveryInitializeEvent>().having(
          (e) => e.aid,
          'aid',
          'F000000002',
        ),
      ]);

      keyStates.add(loaded(aid: 'F000000002', password: '5678'));
      await tester.pumpAndSettle();
      expect(addedEvents(), [
        isA<NfcDiscoveryInitializeEvent>().having(
          (e) => e.password,
          'password',
          '5678',
        ),
      ]);
    });

    testWidgets('only resumes when an unchanged key reloads.', (
      tester,
    ) async {
      await pumpKeyPage(tester);

      keyStates.add(KeyReloadInProgress(keyWithImage));
      await tester.pumpAndSettle();
      keyStates.add(KeyLoadOnSuccess(keyWithImage));
      await tester.pumpAndSettle();

      expect(addedEvents(), [const NfcDiscoveryResumeEvent()]);
    });

    testWidgets('shows an error snack bar when NFC fails.', (tester) async {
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

  group('menu', () {
    testWidgets('shows the menu tooltip.', (tester) async {
      await pumpKeyPage(tester);
      final context = tester.element(find.byType(KeyPage));

      expect(
        find.byTooltip(MaterialLocalizations.of(context).showMenuTooltip),
        findsOneWidget,
      );
    });

    testWidgets('pauses discovery and opens the edit page on edit.', (
      tester,
    ) async {
      await pumpKeyPage(tester);
      await openMenu(tester);

      await tester.tap(find.text(t.pages.key.edit));
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(addedEvents(), [const NfcDiscoveryPauseEvent()]);
    });

    testWidgets('disables every item while a key is deleted.', (tester) async {
      await pumpKeyPage(tester);
      keyFormStates.add(const KeyFormLoadInProgress());
      await tester.pumpAndSettle();
      await openMenu(tester);

      final items = tester.widgetList<MenuItemButton>(
        find.byType(MenuItemButton),
      );
      expect(items.map((item) => item.onPressed), [isNull, isNull]);
    });

    testWidgets('disables every item while the key reloads.', (tester) async {
      await pumpKeyPage(tester);
      keyStates.add(KeyReloadInProgress(keyWithImage));
      await tester.pumpAndSettle();
      await openMenu(tester);

      final items = tester.widgetList<MenuItemButton>(
        find.byType(MenuItemButton),
      );
      expect(items.map((item) => item.onPressed), [isNull, isNull]);
    });
  });

  group('delete', () {
    Future<void> openDeleteDialog(WidgetTester tester) async {
      await openMenu(tester);
      await tester.tap(find.text(t.pages.key.delete));
      await tester.pumpAndSettle();
    }

    testWidgets('pauses discovery in the dialog and resumes it on cancel.', (
      tester,
    ) async {
      await pumpKeyPage(tester);
      await openDeleteDialog(tester);
      expect(find.text(t.pages.key.deleteDialog.title), findsOneWidget);
      expect(addedEvents(), const [NfcDiscoveryPauseEvent()]);

      await tester.tap(find.text(t.general.cancel));
      await tester.pumpAndSettle();

      expect(addedEvents(), const [NfcDiscoveryResumeEvent()]);
      verifyNever(() => keyFormCubit.delete(any()));
    });

    testWidgets('deletes the key on confirm.', (tester) async {
      await pumpKeyPage(tester);
      await openDeleteDialog(tester);

      await tester.tap(find.text(t.general.ok));
      await tester.pumpAndSettle();

      verify(() => keyFormCubit.delete(id)).called(1);
      expect(addedEvents(), const [NfcDiscoveryPauseEvent()]);
    });

    testWidgets(
      'shows a snack bar, evicts the image and returns to the list on '
      'success.',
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

    testWidgets('shows an error and resumes discovery on failure.', (
      tester,
    ) async {
      await pumpKeyPage(tester);

      keyFormStates.add(const KeyFormLoadOnFailure());
      await tester.pumpAndSettle();

      expect(find.text(t.general.error), findsOneWidget);
      expect(addedEvents(), const [NfcDiscoveryResumeEvent()]);
    });
  });
}

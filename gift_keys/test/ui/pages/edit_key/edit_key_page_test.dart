import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/edit_key/edit_key_page.dart';
import 'package:gift_keys/ui/pages/key/key_page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  const id = 1;
  const aid = 'F000000001';
  const password = '1234';
  final birthday = DateTime(2025);
  final image = MemoryFileSystem().file('1.webp')..createSync();
  final giftKey = GiftKey(
    id: id,
    name: 'Name',
    birthday: birthday,
    aid: aid,
    password: password,
  );
  final keyWithImage = GiftKeyWithImage(giftKey: giftKey, image: image);
  final saved = GiftKeyMetaWithImage(
    meta: GiftKeyMeta(id: id, name: 'Name', birthday: birthday),
    image: image,
  );

  late MockKeyCubit keyCubit;
  late MockKeyFormCubit keyFormCubit;
  late MockImageCubit imageCubit;
  late MockNfcDiscoveryBloc nfcDiscoveryBloc;
  late StreamController<KeyState> keyStates;
  late StreamController<KeyFormState> keyFormStates;

  Future<void> updateKey() => keyFormCubit.update(
    id: id,
    imagePath: image.path,
    name: 'Name',
    birthday: birthday,
    aid: aid,
    password: password,
  );

  setUpAll(() => registerFallbackValue(const NfcDiscoveryPauseEvent()));

  setUp(() {
    keyCubit = MockKeyCubit();
    keyFormCubit = MockKeyFormCubit();
    imageCubit = MockImageCubit();
    nfcDiscoveryBloc = MockNfcDiscoveryBloc();
    keyStates = StreamController();
    keyFormStates = StreamController();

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
    when(updateKey).thenAnswer((_) => Future<void>.value());
    whenListen(
      imageCubit,
      const Stream<ImageState>.empty(),
      initialState: const ImageInitial(),
    );
    whenListen(
      nfcDiscoveryBloc,
      const Stream<NfcDiscoveryState>.empty(),
      initialState: const NfcDiscoveryLoadInProgress(),
    );

    Injector.instance
      ..registerFactory<KeyFormCubit>(() => keyFormCubit)
      ..registerFactory<ImageCubit>(() => imageCubit);
  });

  tearDown(() async {
    // A close only completes once a listener got the done event.
    unawaited(keyStates.close());
    unawaited(keyFormStates.close());
    imageCache.clear();
    await Injector.instance.reset();
  });

  List<NfcDiscoveryEvent> addedEvents() => verify(
    () => nfcDiscoveryBloc.add(captureAny()),
  ).captured.cast<NfcDiscoveryEvent>();

  group('page', () {
    /// Shows the page above a home route, so a pop has somewhere to go.
    Future<void> pump(WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/edit',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Text('home'),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, _) => EditKeyPage(keyWithImage: keyWithImage),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        TranslationProvider(
          child: MultiBlocProvider(
            providers: [
              BlocProvider<KeyCubit>.value(value: keyCubit),
              BlocProvider<NfcDiscoveryBloc>.value(value: nfcDiscoveryBloc),
            ],
            child: MaterialApp.router(
              theme: CustomTheme.lightTheme,
              routerConfig: router,
            ),
          ),
        ),
      );
    }

    // ignore: missing-test-assertion, verify is sufficient.
    testWidgets('updates the key with the shown values.', (tester) async {
      await pump(tester);

      await tester.tap(find.byType(FilledButton));

      verify(updateKey).called(1);
    });

    testWidgets('reloads the key after saving.', (
      tester,
    ) async {
      await pump(tester);
      final cached = FileImage(image);
      imageCache.putIfAbsent(
        cached,
        () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
      );

      keyFormStates.add(KeyFormLoadOnSuccess(saved));
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(imageCache.statusForKey(cached).untracked, isTrue);
      verify(() => keyCubit.load(id)).called(1);
    });

    testWidgets('stays open and keeps discovery paused when saving fails.', (
      tester,
    ) async {
      await pump(tester);

      keyFormStates
        ..add(const KeyFormLoadInProgress())
        ..add(const KeyFormLoadOnFailure());
      await tester.pumpAndSettle();

      expect(find.byType(EditKeyPage), findsOneWidget);
      verifyNever(() => nfcDiscoveryBloc.add(any()));
      verifyNever(() => keyCubit.load(any()));
    });

    testWidgets('keeps the page and discovery paused on back while saving.', (
      tester,
    ) async {
      await pump(tester);
      keyFormStates.add(const KeyFormLoadInProgress());
      await tester.pump();

      await tester.binding.handlePopRoute();
      // The spinner never settles, so wait out a route transition instead.
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(EditKeyPage), findsOneWidget);
      verifyNever(() => nfcDiscoveryBloc.add(any()));
    });
  });

  group('from the key page', () {
    late MockLoadKeyUseCase loadKey;
    late MockNfcStatusCubit nfcStatusCubit;

    setUp(() {
      loadKey = MockLoadKeyUseCase();
      when(() => loadKey(id)).thenAnswer((_) async => keyWithImage);
      nfcStatusCubit = MockNfcStatusCubit();
      whenListen(
        nfcStatusCubit,
        const Stream<NfcStatusState>.empty(),
        initialState: const NfcStatusLoadOnSuccess(isEnabled: true),
      );
      when(nfcStatusCubit.check).thenAnswer((_) => Future<void>.value());
      Injector.instance
        ..registerFactory<KeyCubit>(() => KeyCubit(loadKey))
        ..registerFactory<NfcDiscoveryBloc>(() => nfcDiscoveryBloc)
        ..registerFactory<NfcStatusCubit>(() => nfcStatusCubit);
    });

    Future<void> pumpEditPage(WidgetTester tester) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp.router(
            theme: CustomTheme.lightTheme,
            routerConfig: keyRouter(
              id: id,
              editPage: (keyWithImage) =>
                  EditKeyPage(keyWithImage: keyWithImage),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.pages.key.edit));
      await tester.pumpAndSettle();
      clearInteractions(nfcDiscoveryBloc);
    }

    testWidgets('returns to the key and reloads it, then resumes on back.', (
      tester,
    ) async {
      await pumpEditPage(tester);
      // Back after a save that failed halfway still shows the saved row.
      when(() => loadKey(id)).thenAnswer(
        (_) async => GiftKeyWithImage(
          giftKey: GiftKey(
            id: id,
            name: 'Saved name',
            birthday: birthday,
            aid: aid,
            password: password,
          ),
          image: image,
        ),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(KeyPage), findsOneWidget);
      expect(find.byType(EditKeyPage), findsNothing);
      expect(find.text('Saved name'), findsOneWidget);
      expect(addedEvents(), [const NfcDiscoveryResumeEvent()]);
    });

    testWidgets('resumes discovery only with the saved AID after saving.', (
      tester,
    ) async {
      final newKey = GiftKeyWithImage(
        giftKey: GiftKey(
          id: id,
          name: 'Name',
          birthday: birthday,
          aid: 'F000000002',
          password: password,
        ),
        image: image,
      );
      await pumpEditPage(tester);
      final reload = Completer<GiftKeyWithImage>();
      when(() => loadKey(id)).thenAnswer((_) => reload.future);

      keyFormStates.add(KeyFormLoadOnSuccess(saved));
      await tester.pumpAndSettle();

      expect(find.byType(KeyPage), findsOneWidget);
      verifyNever(() => nfcDiscoveryBloc.add(any()));

      reload.complete(newKey);
      await tester.pumpAndSettle();

      expect(addedEvents(), [
        isA<NfcDiscoveryInitializeEvent>().having(
          (e) => e.aid,
          'aid',
          'F000000002',
        ),
        const NfcDiscoveryResumeEvent(),
      ]);
    });

    testWidgets('stops discovery when reloading after saving fails.', (
      tester,
    ) async {
      await pumpEditPage(tester);
      when(() => loadKey(id)).thenThrow(const KeyNotFoundException());

      keyFormStates.add(KeyFormLoadOnSuccess(saved));
      await tester.pumpAndSettle();

      expect(addedEvents(), [const NfcDiscoveryFailEvent()]);
    });

    testWidgets(
      'only resumes discovery after saving an unchanged AID and PIN.',
      (tester) async {
        await pumpEditPage(tester);

        keyFormStates.add(KeyFormLoadOnSuccess(saved));
        await tester.pumpAndSettle();

        expect(addedEvents(), [const NfcDiscoveryResumeEvent()]);
      },
    );
  });
}

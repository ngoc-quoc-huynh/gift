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
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/discard_picked_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/edit_key/edit_key_page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final keyRepository = MockKeyRepository();
  final launcherRepository = MockLauncherRepository();

  setUpAll(
    () => Injector.instance
      ..registerSingleton<ImageRepository>(imageRepository)
      ..registerFactory(
        () => ImageCubit(
          PickImageUseCase(imageRepository),
          DiscardPickedImageUseCase(imageRepository),
        ),
      )
      ..registerSingleton<KeyRepository>(keyRepository)
      ..registerFactory(
        () => KeyFormCubit(
          AddKeyUseCase(keyRepository, imageRepository),
          UpdateKeyUseCase(keyRepository, imageRepository),
          DeleteKeyUseCase(keyRepository, imageRepository),
        ),
      )
      ..registerSingleton<LauncherRepository>(launcherRepository),
  );

  tearDown(() {
    reset(imageRepository);
    reset(keyRepository);
  });

  tearDownAll(Injector.instance.reset);

  group('Submit', () {
    const aid = 'F000000001';
    const password = '1234';
    final birthday = DateTime(2025);
    const name = 'Name';
    const id = 1;
    final giftKey = GiftKey(
      id: id,
      name: name,
      birthday: birthday,
      aid: aid,
      password: password,
    );
    final giftKeyMeta = GiftKeyMeta(id: id, name: name, birthday: birthday);
    final image = MemoryFileSystem().file('test.webp')..createSync();
    final theme = CustomTheme.lightTheme;

    testWidgets('returns correctly after success.', (tester) async {
      when(
        () => keyRepository.updateKey(
          GiftKey(
            id: id,
            name: name,
            birthday: birthday,
            aid: aid,
            password: password,
          ),
        ),
      ).thenAnswer((_) async => giftKeyMeta);
      when(
        () => imageRepository.saveImage(image.path, id: id),
      ).thenAnswer((_) => Future.value());
      when(() => imageRepository.imageFile(id)).thenReturn(image);

      final keyMetasBloc = MockKeyMetasCubit();
      whenListen(
        keyMetasBloc,
        const Stream<KeyMetasState>.empty(),
        initialState: KeyMetasLoadOnSuccess([
          GiftKeyMetaWithImage(meta: giftKeyMeta, image: image),
        ]),
      );
      final keyBloc = MockKeyCubit();
      whenListen(
        keyBloc,
        const Stream<KeyState>.empty(),
        initialState: KeyLoadOnSuccess(
          GiftKeyWithImage(giftKey: giftKey, image: image),
        ),
      );
      when(() => keyBloc.load(id)).thenAnswer((_) => Future<void>.value());
      final nfcDiscoveryBloc = MockNfcDiscoveryBloc();
      whenListen(
        nfcDiscoveryBloc,
        const Stream<NfcDiscoveryState>.empty(),
        initialState: const NfcDiscoveryLoadInProgress(),
      );

      final goRouter = GoRouter(
        initialLocation: '/edit-key',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(),
            routes: [
              GoRoute(
                path: 'edit-key',
                builder: (_, _) => EditKeyPage(
                  keyWithImage: GiftKeyWithImage(
                    giftKey: giftKey,
                    image: image,
                  ),
                ),
              ),
            ],
          ),
        ],
      );

      final widget = MultiBlocProvider(
        providers: [
          BlocProvider<KeyMetasCubit>(create: (_) => keyMetasBloc),
          BlocProvider<KeyCubit>(create: (_) => keyBloc),
          BlocProvider<NfcDiscoveryBloc>(create: (_) => nfcDiscoveryBloc),
        ],
        child: MaterialApp.router(theme: theme, routerConfig: goRouter),
      );
      await tester.pumpWidget(
        TranslationProvider(child: widget),
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(goRouter.canPop(), false);
      verify(
        () => keyRepository.updateKey(
          GiftKey(
            id: id,
            name: name,
            birthday: birthday,
            aid: aid,
            password: password,
          ),
        ),
      ).called(1);
      verify(() => imageRepository.saveImage(image.path, id: id)).called(1);
      verify(() => keyBloc.load(id)).called(1);
      verify(
        () => nfcDiscoveryBloc.add(const NfcDiscoveryResumeEvent()),
      ).called(1);
    });

    testWidgets('shows snack bar on error.', (tester) async {
      when(
        () => keyRepository.updateKey(
          GiftKey(
            id: id,
            name: name,
            birthday: birthday,
            aid: aid,
            password: password,
          ),
        ),
      ).thenThrow(const KeyStorageException());
      when(
        () => imageRepository.saveImage(image.path, id: id),
      ).thenAnswer((_) => Future.value());

      final widget = MaterialApp(
        theme: theme,
        home: EditKeyPage(
          keyWithImage: GiftKeyWithImage(giftKey: giftKey, image: image),
        ),
      );
      await tester.pumpWidget(
        TranslationProvider(child: widget),
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      final snackBar = find.byType(SnackBar);
      expect(snackBar, findsOneWidget);
      final snackBarWidget = tester.widget<SnackBar>(snackBar);
      expect(snackBarWidget.backgroundColor, theme.colorScheme.error);

      verify(
        () => keyRepository.updateKey(
          GiftKey(
            id: id,
            name: name,
            birthday: birthday,
            aid: aid,
            password: password,
          ),
        ),
      ).called(1);
      verify(() => imageRepository.saveImage(image.path, id: id)).called(1);
    });

    testWidgets('keeps NFC discovery paused when back is blocked by a save.', (
      tester,
    ) async {
      when(
        () => imageRepository.saveImage(image.path, id: id),
      ).thenAnswer((_) => Completer<void>().future);
      final nfcDiscoveryBloc = MockNfcDiscoveryBloc();
      whenListen(
        nfcDiscoveryBloc,
        const Stream<NfcDiscoveryState>.empty(),
        initialState: const NfcDiscoveryLoadInProgress(),
      );

      await tester.pumpWidget(
        TranslationProvider(
          child: BlocProvider<NfcDiscoveryBloc>.value(
            value: nfcDiscoveryBloc,
            child: MaterialApp(
              theme: theme,
              home: EditKeyPage(
                keyWithImage: GiftKeyWithImage(giftKey: giftKey, image: image),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();

      expect(find.byType(EditKeyPage), findsOneWidget);
      verifyNever(() => nfcDiscoveryBloc.add(const NfcDiscoveryResumeEvent()));
    });
  });
}

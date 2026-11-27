import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/blocs/key/bloc.dart';
import 'package:gift_keys/domain/blocs/key_metas/bloc.dart';
import 'package:gift_keys/domain/blocs/nfc_discovery/bloc.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/key.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/theme.dart';
import 'package:gift_keys/ui/pages/edit_key/page.dart';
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
      ..registerSingleton<KeyRepository>(keyRepository)
      ..registerSingleton<LauncherRepository>(launcherRepository),
  );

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
    final theme = CustomTheme.lightTheme(const TextTheme());

    testWidgets('returns correctly after success.', (tester) async {
      when(() => imageRepository.loadImage(id)).thenReturn(image);
      when(
        () => keyRepository.updateKey(
          id: id,
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).thenAnswer((_) async => giftKeyMeta);
      when(
        () => imageRepository.moveImageToAppDir(image.path, id),
      ).thenAnswer((_) => Future.value());

      final keyMetasBloc = MockKeyMetasBloc();
      whenListen(
        keyMetasBloc,
        const Stream<KeyMetasState>.empty(),
        initialState: KeyMetasLoadOnSuccess([giftKeyMeta]),
      );
      final keyBloc = MockKeyBloc();
      whenListen(
        keyBloc,
        const Stream<KeyState>.empty(),
        initialState: KeyLoadOnSuccess(giftKey),
      );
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
                builder: (_, _) => EditKeyPage(giftKey: giftKey),
              ),
            ],
          ),
        ],
      );

      final widget = MultiBlocProvider(
        providers: [
          BlocProvider<KeyMetasBloc>(create: (_) => keyMetasBloc),
          BlocProvider<KeyBloc>(create: (_) => keyBloc),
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
      verify(() => imageRepository.loadImage(id)).called(1);
      verify(
        () => keyRepository.updateKey(
          id: id,
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).called(1);
      verify(() => imageRepository.moveImageToAppDir(image.path, id)).called(1);
      verify(
        () => keyMetasBloc.add(KeyMetasUpdateEvent(giftKeyMeta)),
      ).called(1);
      verify(() => keyBloc.add(const KeyInitializeEvent())).called(1);
      verify(
        () => nfcDiscoveryBloc.add(const NfcDiscoveryResumeEvent()),
      ).called(1);
    });

    testWidgets('shows snack bar on error.', (tester) async {
      when(() => imageRepository.loadImage(id)).thenReturn(image);
      when(
        () => keyRepository.updateKey(
          id: id,
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).thenThrow(const KeyStorageException());

      final widget = MaterialApp(
        theme: theme,
        home: EditKeyPage(giftKey: giftKey),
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

      verify(() => imageRepository.loadImage(id)).called(1);
      verify(
        () => keyRepository.updateKey(
          id: id,
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).called(1);
      verifyNever(() => imageRepository.moveImageToAppDir(image.path, id));
    });
  });
}

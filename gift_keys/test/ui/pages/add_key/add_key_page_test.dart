import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/add_key/add_key_page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/widgets/key_form/key_form.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final fileSystem = MemoryFileSystem();
  final savedImage = fileSystem.file('1.webp')..createSync();
  final saved = GiftKeyMetaWithImage(
    meta: GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025)),
    image: savedImage,
  );
  late MockKeyFormCubit keyEditorCubit;
  late MockImageCubit imageCubit;
  late GoRouter router;

  setUpAll(
    () => Injector.instance
      ..registerFactory<KeyEditorCubit>(() => keyEditorCubit)
      ..registerFactory<ImageCubit>(() => imageCubit),
  );

  tearDownAll(Injector.instance.reset);

  setUp(() {
    keyEditorCubit = MockKeyFormCubit();
    imageCubit = MockImageCubit();
    whenListen(
      imageCubit,
      const Stream<ImageState>.empty(),
      initialState: const ImageInitial(),
    );
    router = GoRouter(
      initialLocation: '/add-key',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('home'),
          routes: [
            GoRoute(path: 'add-key', builder: (_, _) => const AddKeyPage()),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
  });

  tearDown(() => imageCache.clear());

  Future<void> addKey() => keyEditorCubit.add(
    imagePath: 'picked.webp',
    name: 'Name',
    birthday: DateTime(2025),
    aid: 'F000000001',
    password: '1234',
  );

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp.router(
        theme: CustomTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('adds the key with the submitted values.', (tester) async {
    whenListen(
      keyEditorCubit,
      const Stream<KeyEditorState>.empty(),
      initialState: const KeyEditorInitial(),
    );
    when(addKey).thenAnswer((_) => Future<void>.value());
    await pump(tester);

    tester
        .widget<KeyForm>(find.byType(KeyForm))
        .onSubmitted(
          imagePath: 'picked.webp',
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        );

    verify(addKey).called(1);
  });

  testWidgets('closes and drops the cached image after saving.', (
    tester,
  ) async {
    final image = FileImage(savedImage);
    imageCache.putIfAbsent(
      image,
      () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
    );
    whenListen(
      keyEditorCubit,
      Stream.value(KeyEditorLoadOnSuccess(saved)),
      initialState: const KeyEditorLoadInProgress(),
    );

    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(imageCache.statusForKey(image).untracked, isTrue);
  });

  testWidgets('stays open when saving fails.', (tester) async {
    whenListen(
      keyEditorCubit,
      Stream.value(const KeyEditorLoadOnFailure()),
      initialState: const KeyEditorLoadInProgress(),
    );

    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.byType(AddKeyPage), findsOneWidget);
  });
}

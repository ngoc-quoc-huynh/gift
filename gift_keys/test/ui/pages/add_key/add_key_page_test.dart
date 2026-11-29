import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/add_key/add_key_page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/widgets/form_field/date_form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/text_form_field.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final fileSystem = MemoryFileSystem();
  final pickedImage = fileSystem.file('picked.webp')..createSync();
  final savedImage = fileSystem.file('1.webp')..createSync();
  final saved = GiftKeyMetaWithImage(
    meta: GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025)),
    image: savedImage,
  );
  late MockKeyFormCubit keyFormCubit;
  late MockImageCubit imageCubit;
  late GoRouter router;

  setUpAll(
    () => Injector.instance
      ..registerFactory<KeyFormCubit>(() => keyFormCubit)
      ..registerFactory<ImageCubit>(() => imageCubit),
  );

  tearDownAll(Injector.instance.reset);

  setUp(() {
    keyFormCubit = MockKeyFormCubit();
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
  });

  tearDown(() => imageCache.clear());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp.router(
        theme: CustomTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );

  testWidgets('adds the key with the entered values.', (tester) async {
    whenListen(
      keyFormCubit,
      const Stream<KeyFormState>.empty(),
      initialState: const KeyFormInitial(),
    );
    whenListen(
      imageCubit,
      Stream.value(ImagePickOnSuccess(pickedImage)),
      initialState: const ImageInitial(),
    );
    when(
      () => keyFormCubit.add(
        imagePath: pickedImage.path,
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
    ).thenAnswer((_) => Future<void>.value());
    final fields = find.byType(CustomTextFormField);

    await withClock(.fixed(DateTime(2025, 1, 31)), () async {
      await pump(tester);
      await tester.enterText(fields.first, 'Name');
      await tester.tap(find.byType(DateFormField));
      await tester.pump();
    });
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('1'),
      ),
    );
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.enterText(fields.at(1), 'F000000001');
    await tester.enterText(fields.at(2), '1234');
    await tester.tap(find.byType(FilledButton));

    expect(
      verify(
        () => keyFormCubit.add(
          imagePath: pickedImage.path,
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ).callCount,
      1,
    );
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
      keyFormCubit,
      Stream.value(KeyFormLoadOnSuccess(saved)),
      initialState: const KeyFormLoadInProgress(),
    );

    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(imageCache.statusForKey(image).untracked, isTrue);
  });

  testWidgets('stays open and shows an error when saving fails.', (
    tester,
  ) async {
    whenListen(
      keyFormCubit,
      Stream.value(const KeyFormLoadOnFailure()),
      initialState: const KeyFormLoadInProgress(),
    );

    await pump(tester);
    await tester.pump();

    expect(find.byType(AddKeyPage), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}

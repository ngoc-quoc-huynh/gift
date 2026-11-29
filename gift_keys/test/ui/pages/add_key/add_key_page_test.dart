import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/add_key/add_key_page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/widgets/form_field/date_form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_button.dart';
import 'package:gift_keys/ui/widgets/form_field/text_form_field.dart';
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
        () => ImageCubit(PickImageUseCase(imageRepository)),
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

  tearDownAll(Injector.instance.reset);

  setUp(
    () => when(
      () => imageRepository.deleteTempImage(any()),
    ).thenAnswer((_) => Future<void>.value()),
  );

  group('Submit', () {
    const aid = 'F000000001';
    const password = '1234';
    final birthday = DateTime(2025);
    const name = 'Name';
    const id = 1;
    final giftKey = GiftKeyMeta(id: id, name: name, birthday: birthday);
    final image = MemoryFileSystem().file('test.png')..createSync();
    final compressedImage = MemoryFileSystem().file('test.webp')..createSync();
    final theme = CustomTheme.lightTheme;
    const screenWidth = 800;

    testWidgets('returns correctly after success.', (tester) async {
      when(imageRepository.pickImageFromGallery).thenAnswer((_) async => image);
      when(
        () => imageRepository.compressImage(image.path, minWidth: screenWidth),
      ).thenAnswer((_) async => compressedImage);
      when(
        () => keyRepository.saveKey(
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).thenAnswer((_) async => giftKey);
      when(
        () => imageRepository.saveImage(compressedImage.path, id: id),
      ).thenAnswer((_) => Future.value());

      final bloc = MockKeyMetasCubit();
      whenListen(
        bloc,
        Stream.value(
          KeyMetasLoadOnSuccess([
            GiftKeyMetaWithImage(meta: giftKey, image: compressedImage),
          ]),
        ),
        initialState: const KeyMetasLoadOnSuccess([]),
      );
      when(() => imageRepository.imageFile(id)).thenReturn(compressedImage);

      final goRouter = GoRouter(
        initialLocation: '/add-key',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(),
            routes: [
              GoRoute(path: 'add-key', builder: (_, _) => const AddKeyPage()),
            ],
          ),
        ],
      );

      final textFormFields = find.byType(CustomTextFormField);
      await withClock(.fixed(DateTime(2025)), () async {
        final widget = BlocProvider<KeyMetasCubit>(
          create: (_) => bloc,
          child: MaterialApp.router(theme: theme, routerConfig: goRouter),
        );
        await tester.pumpWidget(
          TranslationProvider(child: widget),
        );
        await tester.tap(find.byType(ImagePickerButton));
        await tester.pump();

        await tester.enterText(textFormFields.first, name);

        await tester.tap(find.byType(DateFormField));
        await tester.pump();
      });

      await tester.tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('1'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pump();

      await tester.enterText(textFormFields.at(1), aid);
      await tester.enterText(textFormFields.at(2), password);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(goRouter.canPop(), false);
      verify(imageRepository.pickImageFromGallery).called(1);
      verify(
        () => imageRepository.compressImage(image.path, minWidth: screenWidth),
      ).called(1);
      verify(
        () => keyRepository.saveKey(
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).called(1);
      verify(
        () => imageRepository.saveImage(compressedImage.path, id: id),
      ).called(1);
    });

    testWidgets('shows snack bar on error.', (tester) async {
      when(imageRepository.pickImageFromGallery).thenAnswer((_) async => image);
      when(
        () => imageRepository.compressImage(image.path, minWidth: screenWidth),
      ).thenAnswer((_) async => compressedImage);
      when(
        () => keyRepository.saveKey(
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).thenThrow(const KeyStorageException());

      final textFormFields = find.byType(CustomTextFormField);
      await withClock(.fixed(DateTime(2025)), () async {
        final widget = MaterialApp(theme: theme, home: const AddKeyPage());
        await tester.pumpWidget(
          TranslationProvider(child: widget),
        );

        await tester.tap(find.byType(ImagePickerButton).first);
        await tester.pump();

        await tester.enterText(textFormFields.first, name);

        await tester.tap(find.byType(DateFormField));
        await tester.pump();
      });

      await tester.tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('1'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pump();

      await tester.enterText(textFormFields.at(1), aid);
      await tester.enterText(textFormFields.at(2), password);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      final snackBar = find.byType(SnackBar);
      expect(snackBar, findsOneWidget);
      final snackBarWidget = tester.widget<SnackBar>(snackBar);
      expect(snackBarWidget.backgroundColor, theme.colorScheme.error);

      verify(imageRepository.pickImageFromGallery).called(1);
      verify(
        () => imageRepository.compressImage(
          image.path,
          minWidth: any(named: 'minWidth'),
        ),
      ).called(1);
      verify(
        () => keyRepository.saveKey(
          name: name,
          birthday: birthday,
          aid: aid,
          password: password,
        ),
      ).called(1);
      verifyNever(
        () => imageRepository.saveImage(compressedImage.path, id: id),
      );
    });
  });
}

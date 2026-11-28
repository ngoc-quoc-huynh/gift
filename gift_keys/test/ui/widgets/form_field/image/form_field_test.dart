import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/use_cases/load_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/image/button.dart';
import 'package:gift_keys/ui/widgets/form_field/image/form_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final pickedImage = MemoryFileSystem().file('picked.png')..createSync();

  tearDown(() => reset(imageRepository));

  Future<GlobalKey<FormFieldState<File>>> pump(
    WidgetTester tester, {
    File? initialValue,
  }) async {
    final cubit = ImageCubit(
      LoadImageUseCase(imageRepository),
      PickImageUseCase(imageRepository),
    );
    addTearDown(cubit.close);
    final fieldKey = GlobalKey<FormFieldState<File>>();
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: BlocProvider<ImageCubit>.value(
              value: cubit,
              child: ImagePickerFormField(
                key: fieldKey,
                initialValue: initialValue,
                validationMessage: 'validation',
              ),
            ),
          ),
        ),
      ),
    );

    return fieldKey;
  }

  testWidgets('sets the picked image as the field value.', (tester) async {
    final compressedImage = MemoryFileSystem().file('compressed.webp')
      ..createSync();
    when(
      imageRepository.pickImageFromGallery,
    ).thenAnswer((_) async => pickedImage);
    when(
      () => imageRepository.compressImage(pickedImage.path, minWidth: 800),
    ).thenAnswer((_) async => compressedImage);
    final fieldKey = await pump(tester);

    await tester.tap(find.byType(ImagePickerButton));
    await tester.pump();

    expect(fieldKey.currentState!.value, compressedImage);
  });

  testWidgets('keeps the value and shows an error when picking fails.', (
    tester,
  ) async {
    when(
      imageRepository.pickImageFromGallery,
    ).thenThrow(const ImagePickException());
    final fieldKey = await pump(tester, initialValue: pickedImage);

    await tester.tap(find.byType(ImagePickerButton));
    await tester.pump();

    expect(fieldKey.currentState!.value, pickedImage);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}

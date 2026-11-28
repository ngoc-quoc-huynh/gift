import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('taps returns correctly.', (tester) async {
    final cubit = ImageCubit(
      LoadImageUseCase(imageRepository),
      PickImageUseCase(imageRepository),
    );
    addTearDown(cubit.close);
    final pickedImage = MemoryFileSystem().file('test.png')..createSync();
    when(
      imageRepository.pickImageFromGallery,
    ).thenAnswer((_) async => pickedImage);
    final compressedImage = MemoryFileSystem().file('test.png')..createSync();
    when(
      () => imageRepository.compressImage(pickedImage.path, minWidth: 800),
    ).thenAnswer((_) async => compressedImage);

    final widget = MaterialApp(
      home: BlocProvider<ImageCubit>.value(
        value: cubit,
        child: ImagePickerFormField(
          initialValue: null,
          validationMessage: 'validation',
        ),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );
    await tester.tap(find.byType(ImagePickerButton));
    await tester.pump();

    expect(cubit.state, compressedImage);
  });
}

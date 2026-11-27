import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/blocs/value/cubit.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/image/button.dart';
import 'package:gift_keys/ui/widgets/form_field/image/form_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final launcherRepository = MockLauncherRepository();

  setUpAll(
    () => Injector.instance
      ..registerSingleton<ImageRepository>(imageRepository)
      ..registerSingleton<LauncherRepository>(launcherRepository),
  );

  tearDownAll(Injector.instance.reset);

  testWidgets('taps returns correctly.', (tester) async {
    final cubit = MockValueCubit<File?>();
    final controller = StreamController<File?>();
    addTearDown(controller.close);
    whenListen(cubit, controller.stream);
    final pickedImage = MemoryFileSystem().file('test.png')..createSync();
    when(
      imageRepository.pickImageFromGallery,
    ).thenAnswer((_) async => pickedImage);
    final compressedImage = MemoryFileSystem().file('test.png')..createSync();
    when(() => imageRepository.compressImage(pickedImage.path, 800)).thenAnswer(
      (
        _,
      ) async {
        controller.add(compressedImage);
        return compressedImage;
      },
    );

    final widget = MaterialApp(
      home: BlocProvider<FileValueCubit>(
        create: (_) => cubit,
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
    verify(() => cubit.update(compressedImage)).called(1);
  });
}

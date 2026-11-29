import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_form_field.dart';
import 'package:gift_keys/ui/widgets/form_field/page/form_field_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  setUpAll(
    () => Injector.instance
      ..registerSingleton<ImageRepository>(imageRepository)
      ..registerFactory(
        () => ImageCubit(PickImageUseCase(imageRepository)),
      ),
  );

  tearDownAll(Injector.instance.reset);

  testWidgets('passes the image to the image field.', (tester) async {
    final bloc = MockKeyFormCubit();
    whenListen(
      bloc,
      const Stream<KeyFormState>.empty(),
      initialState: const KeyFormInitial(),
    );
    final file = MemoryFileSystem().file('test.png')..createSync();

    final widget = MaterialApp(
      home: BlocProvider<KeyFormCubit>(
        create: (_) => bloc,
        child: FormFieldPage(
          title: 'Title',
          buttonTitle: 'Button',
          image: file,
          giftKey: GiftKey(
            id: 1,
            name: 'Name',
            birthday: DateTime(2025),
            aid: 'Aid',
            password: 'Password',
          ),
          onSubmitted: (_, _, _, _, _) {
            return;
          },
        ),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );

    final field = tester.widget<ImagePickerFormField>(
      find.byType(ImagePickerFormField),
    );
    expect(field.initialValue, file);
  });
}

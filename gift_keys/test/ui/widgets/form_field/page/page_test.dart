import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/use_cases/load_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/page/page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  setUpAll(
    () => Injector.instance
      ..registerSingleton<ImageRepository>(imageRepository)
      ..registerFactory(
        () => ImageCubit(
          LoadImageUseCase(imageRepository),
          PickImageUseCase(imageRepository),
        ),
      ),
  );

  tearDownAll(Injector.instance.reset);

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('loads image correctly if provided.', (tester) async {
    final bloc = MockKeyFormCubit();
    whenListen(
      bloc,
      const Stream<KeyFormState>.empty(),
      initialState: const KeyFormInitial(),
    );
    final file = MemoryFileSystem().file('test.png')..createSync();
    when(() => imageRepository.imageFile(1)).thenReturn(file);

    final widget = MaterialApp(
      home: BlocProvider<KeyFormCubit>(
        create: (_) => bloc,
        child: FormFieldPage(
          title: 'Title',
          buttonTitle: 'Button',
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

    verify(() => imageRepository.imageFile(1)).called(1);
  });
}

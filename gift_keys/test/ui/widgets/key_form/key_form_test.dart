import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_form_field.dart';
import 'package:gift_keys/ui/widgets/key_form/key_form.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';

void main() {
  final theme = CustomTheme.lightTheme;
  late MockKeyFormCubit keyFormCubit;
  late MockImageCubit imageCubit;

  setUpAll(
    () => Injector.instance.registerFactory<ImageCubit>(() => imageCubit),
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
  });

  Future<void> pump(WidgetTester tester, {GiftKeyWithImage? initial}) =>
      tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            theme: theme,
            home: BlocProvider<KeyFormCubit>.value(
              value: keyFormCubit,
              child: KeyForm(
                title: 'Title',
                buttonTitle: 'Button',
                initial: initial,
                onSubmitted: ({
                  required imagePath,
                  required name,
                  required birthday,
                  required aid,
                  required password,
                }) {},
              ),
            ),
          ),
        ),
      );

  testWidgets('passes the image to the image field.', (tester) async {
    whenListen(
      keyFormCubit,
      const Stream<KeyFormState>.empty(),
      initialState: const KeyFormInitial(),
    );
    final image = MemoryFileSystem().file('test.png')..createSync();

    await pump(
      tester,
      initial: GiftKeyWithImage(
        giftKey: GiftKey(
          id: 1,
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        ),
        image: image,
      ),
    );

    final field = tester.widget<ImagePickerFormField>(
      find.byType(ImagePickerFormField),
    );
    expect(field.initialValue, image);
  });

  testWidgets('shows an error snack bar when saving fails.', (tester) async {
    whenListen(
      keyFormCubit,
      Stream.value(const KeyFormLoadOnFailure()),
      initialState: const KeyFormLoadInProgress(),
    );

    await pump(tester);
    await tester.pump();

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.backgroundColor, theme.colorScheme.error);
  });

  testWidgets('shows no snack bar when saving succeeds.', (tester) async {
    final saved = GiftKeyMetaWithImage(
      meta: GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025)),
      image: MemoryFileSystem().file('test.png'),
    );
    whenListen(
      keyFormCubit,
      Stream.value(KeyFormLoadOnSuccess(saved)),
      initialState: const KeyFormLoadInProgress(),
    );

    await pump(tester);
    await tester.pump();

    expect(find.byType(SnackBar), findsNothing);
  });
}

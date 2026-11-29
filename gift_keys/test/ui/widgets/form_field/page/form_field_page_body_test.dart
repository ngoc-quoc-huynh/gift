import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/page/form_field_page_body.dart';
import 'package:gift_keys/ui/widgets/form_field/text_form_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks.dart';

void main() {
  setUpAll(
    () => Injector.instance,
  );

  tearDownAll(Injector.instance.reset);

  group('submit', () {
    final giftKey = GiftKey(
      id: 1,
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    );

    final bloc = MockKeyFormCubit();
    whenListen(
      bloc,
      const Stream<KeyFormState>.empty(),
      initialState: const KeyFormInitial(),
    );
    final fileCubit = MockImageCubit();
    final file = MemoryFileSystem().file('test.webp')..createSync();
    whenListen(
      fileCubit,
      const Stream<ImageState>.empty(),
      initialState: const ImageInitial(),
    );

    String? resultImagePath;
    String? resultName;
    DateTime? resultBirthday;
    String? resultAid;
    String? resultPassword;

    final widget = MaterialApp(
      home: Material(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<KeyFormCubit>(create: (_) => bloc),
            BlocProvider<ImageCubit>(create: (_) => fileCubit),
          ],
          child: Form(
            child: FormFieldPageBody(
              buttonTitle: 'Button',
              giftKey: giftKey,
              image: file,
              onSubmitted: (imagePath, name, birthday, aid, password) {
                resultImagePath = imagePath;
                resultName = name;
                resultBirthday = birthday;
                resultAid = aid;
                resultPassword = password;
              },
            ),
          ),
        ),
      ),
    );

    setUp(() {
      resultImagePath = null;
      resultName = null;
      resultBirthday = null;
      resultAid = null;
      resultPassword = null;
    });

    testWidgets('text.done works correctly.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: widget),
      );
      await tester.enterText(find.byType(CustomTextFormField).last, '1234');
      await tester.testTextInput.receiveAction(.done);

      expect(resultImagePath, file.path);
      expect(resultName, giftKey.name);
      expect(resultBirthday, giftKey.birthday);
      expect(resultAid, giftKey.aid);
      expect(resultPassword, giftKey.password);
    });

    testWidgets('button works correctly.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: widget),
      );
      await tester.tap(find.byType(FilledButton));

      expect(resultImagePath, file.path);
      expect(resultName, giftKey.name);
      expect(resultBirthday, giftKey.birthday);
      expect(resultAid, giftKey.aid);
      expect(resultPassword, giftKey.password);
    });

    testWidgets('trims the name.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: widget),
      );
      await tester.enterText(find.byType(CustomTextFormField).first, ' Bob ');
      await tester.tap(find.byType(FilledButton));

      expect(resultName, 'Bob');
    });
  });
}

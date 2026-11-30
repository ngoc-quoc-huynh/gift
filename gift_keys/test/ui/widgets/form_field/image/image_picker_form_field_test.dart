import 'package:bloc_test/bloc_test.dart';
import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_avatar.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_button.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_form_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';

void main() {
  late MockImageCubit cubit;
  final pickedImage = MemoryFileSystem().file('picked.webp')..createSync();

  setUp(() {
    cubit = MockImageCubit();
    when(
      () => cubit.pick(minSide: any(named: 'minSide')),
    ).thenAnswer((_) => Future<void>.value());
  });

  Future<GlobalKey<FormFieldState<File>>> pump(
    WidgetTester tester, {
    File? initialValue,
  }) async {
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

  testWidgets('picks an image at the physical screen width.', (tester) async {
    whenListen(
      cubit,
      const Stream<ImageState>.empty(),
      initialState: const ImageInitial(),
    );
    await pump(tester);

    await tester.tap(find.byType(ImagePickerButton));

    final width = (800 * tester.view.devicePixelRatio).toInt();
    expect(verify(() => cubit.pick(minSide: width)).callCount, 1);
  });

  testWidgets('shows a spinner while picking.', (tester) async {
    whenListen(
      cubit,
      const Stream<ImageState>.empty(),
      initialState: const ImagePickInProgress(),
    );
    await pump(tester);

    final avatar = tester.widget<ImagePickerAvatar>(
      find.byType(ImagePickerAvatar),
    );
    expect(avatar.isPicking, isTrue);
  });

  testWidgets('sets the picked image as the field value.', (tester) async {
    whenListen(
      cubit,
      Stream.value(ImagePickOnSuccess(pickedImage)),
      initialState: const ImageInitial(),
    );
    final fieldKey = await pump(tester);
    await tester.pump();

    expect(fieldKey.currentState!.value, pickedImage);
  });

  testWidgets('keeps the value and shows an error when picking fails.', (
    tester,
  ) async {
    final initialImage = MemoryFileSystem().file('initial.webp')..createSync();
    whenListen(
      cubit,
      Stream.value(const ImagePickOnFailure()),
      initialState: const ImageInitial(),
    );
    final fieldKey = await pump(tester, initialValue: initialImage);
    await tester.pump();

    expect(fieldKey.currentState!.value, initialImage);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows the validation message in the error style.', (
    tester,
  ) async {
    whenListen(
      cubit,
      const Stream<ImageState>.empty(),
      initialState: const ImageInitial(),
    );
    final fieldKey = await pump(tester);

    fieldKey.currentState!.validate();
    await tester.pump();

    final text = tester.widget<Text>(find.text('validation'));
    final context = tester.element(find.text('validation'));
    expect(text.style?.color, Theme.of(context).colorScheme.error);
    expect(
      text.style?.fontSize,
      Theme.of(context).textTheme.bodySmall?.fontSize,
    );
  });
}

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
    ImageState initialState = const ImageInitial(),
    Stream<ImageState> states = const Stream.empty(),
    File? initialValue,
  }) async {
    whenListen(cubit, states, initialState: initialState);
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

  for (final type in [ImagePickerButton, ImagePickerAvatar]) {
    // ignore: missing-test-assertion, verify is sufficient.
    testWidgets('picks an image at the physical screen width on $type tap.', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byType(type));

      final width = tester.view.physicalSize.width.toInt();
      verify(() => cubit.pick(minSide: width)).called(1);
    });
  }

  testWidgets('shows a spinner while picking.', (tester) async {
    await pump(tester, initialState: const ImagePickInProgress());

    final avatar = tester.widget<ImagePickerAvatar>(
      find.byType(ImagePickerAvatar),
    );
    expect(avatar.isPicking, isTrue);
  });

  testWidgets('sets the picked image as the field value.', (tester) async {
    final fieldKey = await pump(
      tester,
      states: Stream.value(ImagePickOnSuccess(pickedImage)),
    );
    await tester.pump();

    expect(fieldKey.currentState!.value, pickedImage);
  });

  testWidgets('keeps the value and shows an error when picking fails.', (
    tester,
  ) async {
    final initialImage = MemoryFileSystem().file('initial.webp')..createSync();
    final fieldKey = await pump(
      tester,
      states: Stream.value(const ImagePickOnFailure()),
      initialValue: initialImage,
    );
    await tester.pump();

    expect(fieldKey.currentState!.value, initialImage);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows the validation message in the error style.', (
    tester,
  ) async {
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

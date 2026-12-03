import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_button.dart';
import 'package:gift_keys/ui/widgets/form_field/text_form_field.dart';
import 'package:gift_keys/ui/widgets/key_form/key_form_body.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

typedef _Submission = ({
  String imagePath,
  String name,
  DateTime birthday,
  String aid,
  String password,
});

void main() {
  final giftKey = GiftKey(
    id: 1,
    name: 'Name',
    birthday: DateTime(2025),
    aid: 'F000000001',
    password: '1234',
  );
  final image = MemoryFileSystem().file('test.webp')..createSync();
  final initial = GiftKeyWithImage(giftKey: giftKey, image: image);
  final expected = (
    imagePath: image.path,
    name: giftKey.name,
    birthday: giftKey.birthday,
    aid: giftKey.aid,
    password: giftKey.password,
  );
  late MockKeyFormCubit keyEditorCubit;
  late MockImageCubit imageCubit;
  _Submission? submission;

  setUpAll(
    () => Injector.instance.registerFactory<ImageCubit>(() => imageCubit),
  );

  tearDownAll(Injector.instance.reset);

  setUp(() {
    submission = null;
    keyEditorCubit = MockKeyFormCubit();
    whenListen(
      keyEditorCubit,
      const Stream<KeyEditorState>.empty(),
      initialState: const KeyEditorInitial(),
    );
    imageCubit = MockImageCubit();
    whenListen(
      imageCubit,
      const Stream<ImageState>.empty(),
      initialState: const ImageInitial(),
    );
  });

  /// Shows the body above a home route, so a pop has somewhere to go.
  Future<void> pump(
    WidgetTester tester, {
    GiftKeyWithImage? initial,
  }) => tester.pumpWidget(
    TranslationProvider(
      child: BlocProvider<KeyEditorCubit>.value(
        value: keyEditorCubit,
        child: MaterialApp(
          theme: CustomTheme.lightTheme,
          initialRoute: '/form',
          routes: {
            '/': (_) => const Text('home'),
            '/form': (_) => Material(
              child: Form(
                child: KeyFormBody(
                  buttonTitle: 'Button',
                  initial: initial,
                  onSubmitted:
                      ({
                        required imagePath,
                        required name,
                        required birthday,
                        required aid,
                        required password,
                      }) => submission = (
                        imagePath: imagePath,
                        name: name,
                        birthday: birthday,
                        aid: aid,
                        password: password,
                      ),
                ),
              ),
            ),
          },
        ),
      ),
    ),
  );

  group('submit', () {
    testWidgets('submits the values with the done action.', (tester) async {
      await pump(tester, initial: initial);
      await tester.showKeyboard(find.byType(CustomTextFormField).last);
      await tester.testTextInput.receiveAction(.done);

      expect(submission, expected);
    });

    testWidgets('submits the values with the button.', (tester) async {
      await pump(tester, initial: initial);
      await tester.tap(find.byType(FilledButton));

      expect(submission, expected);
    });

    testWidgets('trims the name.', (tester) async {
      await pump(tester, initial: initial);
      await tester.enterText(find.byType(CustomTextFormField).first, ' Bob ');
      await tester.tap(find.byType(FilledButton));

      expect(submission?.name, 'Bob');
    });

    testWidgets('keeps every value after scrolling to the button.', (
      tester,
    ) async {
      // Like a phone with the keyboard open.
      await tester.binding.setSurfaceSize(const Size(400, 300));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pump(tester, initial: initial);
      await tester.enterText(find.byType(CustomTextFormField).first, 'Bob');
      await tester.scrollUntilVisible(
        find.byType(FilledButton),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(FilledButton));

      expect(submission, (
        imagePath: image.path,
        name: 'Bob',
        birthday: giftKey.birthday,
        aid: giftKey.aid,
        password: giftKey.password,
      ));
    });

    testWidgets('shows a long validation message in full.', (tester) async {
      await pump(tester, initial: initial);
      await tester.enterText(find.byType(CustomTextFormField).last, '0' * 128);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      final message = tester.renderObject<RenderParagraph>(
        find.text(t.widgets.form.password.validation.long),
      );
      expect(message.didExceedMaxLines, isFalse);
    });

    testWidgets('does not submit an invalid form.', (tester) async {
      await pump(tester);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(submission, isNull);
      expect(find.text('Please enter a name.'), findsOneWidget);
    });
  });

  testWidgets('allows back navigation when not loading.', (tester) async {
    await pump(tester, initial: initial);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });

  group('while loading', () {
    setUp(
      () => whenListen(
        keyEditorCubit,
        const Stream<KeyEditorState>.empty(),
        initialState: const KeyEditorLoadInProgress(),
      ),
    );

    testWidgets('shows a disabled button with a spinner.', (tester) async {
      await pump(tester, initial: initial);

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
    });

    testWidgets('blocks back navigation.', (tester) async {
      await pump(tester, initial: initial);

      await tester.binding.handlePopRoute();
      // The spinner never settles, so wait out a route transition instead.
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(KeyFormBody), findsOneWidget);
      expect(find.text('home'), findsNothing);
    });

    // ignore: missing-test-assertion, verify is sufficient.
    testWidgets('ignores taps on the form.', (tester) async {
      when(
        () => imageCubit.pick(minSide: any(named: 'minSide')),
      ).thenAnswer((_) => Future<void>.value());
      await pump(tester, initial: initial);

      await tester.tap(find.byType(ImagePickerButton), warnIfMissed: false);

      verifyNever(() => imageCubit.pick(minSide: any(named: 'minSide')));
    });
  });

  group('while an image is picked', () {
    setUp(
      () => whenListen(
        imageCubit,
        const Stream<ImageState>.empty(),
        initialState: const ImagePickInProgress(),
      ),
    );

    testWidgets('disables the button.', (tester) async {
      await pump(tester, initial: initial);

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('ignores the done action.', (tester) async {
      await pump(tester, initial: initial);
      await tester.showKeyboard(find.byType(CustomTextFormField).last);
      await tester.testTextInput.receiveAction(.done);

      expect(submission, isNull);
    });
  });
}

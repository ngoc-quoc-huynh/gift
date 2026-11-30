import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key/key_back_button.dart';
import 'package:gift_keys/ui/pages/key/key_page_builder.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';

void main() {
  final keyWithImage = GiftKeyWithImage(
    giftKey: GiftKey(
      id: 1,
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    ),
    image: MemoryFileSystem().file('1.webp'),
  );

  Future<void> pumpBuilder(WidgetTester tester, KeyState state) async {
    final keyCubit = MockKeyCubit();
    whenListen(keyCubit, const Stream<KeyState>.empty(), initialState: state);

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: BlocProvider<KeyCubit>.value(
            value: keyCubit,
            child: KeyPageBuilder(
              builder: (keyWithImage) => Text(keyWithImage.giftKey.name),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows an empty page while the key loads.', (tester) async {
    await pumpBuilder(tester, const KeyLoadInProgress());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Name'), findsNothing);
    expect(find.text(t.general.error), findsNothing);
  });

  testWidgets('builds the page with the loaded key.', (tester) async {
    await pumpBuilder(tester, KeyLoadOnSuccess(keyWithImage));

    expect(find.text('Name'), findsOneWidget);
  });

  testWidgets('shows an error with a back button when the key failed.', (
    tester,
  ) async {
    await pumpBuilder(tester, const KeyLoadOnFailure());

    expect(find.text(t.general.error), findsOneWidget);
    expect(find.byType(KeyBackButton), findsOneWidget);
  });
}

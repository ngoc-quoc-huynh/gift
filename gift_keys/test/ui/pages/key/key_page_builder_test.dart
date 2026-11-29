import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/pages/key/key_page_builder.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';

void main() {
  testWidgets('throws assertion error when state is not success.', (
    tester,
  ) async {
    final bloc = MockKeyCubit();
    whenListen(
      bloc,
      const Stream<KeyState>.empty(),
      initialState: const KeyLoadInProgress(),
    );

    await tester.pumpWidget(
      BlocProvider<KeyCubit>(
        create: (_) => bloc,
        child: KeyPageBuilder(builder: (_) => const SizedBox.shrink()),
      ),
    );

    expect(
      tester.takeException(),
      isA<AssertionError>().having(
        (e) => e.message,
        'message',
        'At this point, the key should be loaded.',
      ),
    );
  });
}

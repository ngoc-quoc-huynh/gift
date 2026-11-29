import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  late MockKeyMetasCubit keyMetasCubit;

  setUp(() {
    keyMetasCubit = MockKeyMetasCubit();
    whenListen(
      keyMetasCubit,
      const Stream<KeyMetasState>.empty(),
      initialState: const KeyMetasLoadInProgress(),
    );
    when(keyMetasCubit.watch).thenAnswer((_) => Future<void>.value());
    Injector.instance.registerFactory<KeyMetasCubit>(() => keyMetasCubit);
  });

  tearDown(Injector.instance.reset);

  testWidgets('provides the key list and starts watching it.', (tester) async {
    late KeyMetasCubit provided;
    await tester.pumpWidget(
      KeyMetasProvider(
        child: Builder(
          builder: (context) {
            provided = context.read<KeyMetasCubit>();

            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(provided, same(keyMetasCubit));
    verify(keyMetasCubit.watch).called(1);
  });
}

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/reset.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  testWidgets('show returns correctly.', (tester) async {
    final bloc = MockKeyMetasCubit();
    whenListen(
      bloc,
      const Stream<KeyMetasState>.empty(),
      initialState: const KeyMetasLoadOnSuccess([]),
    );
    when(bloc.reset).thenAnswer((_) => Future<void>.value());

    final widget = BlocProvider<KeyMetasCubit>(
      create: (_) => bloc,
      child: TestGoRouter(
        onTestSetup: (context) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => SettingsResetDialog.show(context),
        ),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );
    await tester.pump();
    await tester.tap(find.byType(TextButton).last);

    expect(bloc.state, const KeyMetasLoadOnSuccess([]));
    verify(bloc.reset).called(1);
  });
}

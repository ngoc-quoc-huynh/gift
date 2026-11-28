import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/pages/key_metas/item/image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';

void main() {
  testWidgets('shows the image of the current id.', (tester) async {
    final fileSystem = MemoryFileSystem.test();
    final cubit = MockKeyMetasCubit();
    whenListen(
      cubit,
      const Stream<KeyMetasState>.empty(),
      initialState: const KeyMetasLoadInProgress(),
    );
    when(() => cubit.image(any())).thenAnswer(
      (invocation) =>
          fileSystem.file('${invocation.positionalArguments.first}.jpg'),
    );

    Widget build(int id) => MaterialApp(
      home: BlocProvider<KeyMetasCubit>.value(
        value: cubit,
        // Offstage skips painting, so the missing file is never decoded.
        child: Offstage(
          child: KeyMetaImageBackground(id: id, child: const SizedBox()),
        ),
      ),
    );

    await tester.pumpWidget(build(1));
    await tester.pumpWidget(build(2));

    final box = tester.widget<DecoratedBox>(
      find.byType(DecoratedBox, skipOffstage: false).first,
    );
    final image = (box.decoration as BoxDecoration).image!.image as FileImage;
    expect(image.file.path, endsWith('2.jpg'));
  });
}

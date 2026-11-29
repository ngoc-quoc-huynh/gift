import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/widgets/form_field/text_form_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('submits correctly.', (tester) async {
    bool submitted = false;
    final widget = MaterialApp(
      home: Material(
        child: CustomTextFormField(
          icon: Icons.person,
          label: 'Name',
          textInputAction: .done,
          validator: (_) => null,
          onSubmitted: () => submitted = true,
        ),
      ),
    );
    await tester.pumpWidget(widget);
    await tester.enterText(find.byType(TextField), 'test');
    await tester.testTextInput.receiveAction(.done);

    expect(submitted, isTrue);
  });
}

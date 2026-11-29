import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/date_form_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final date = DateTime(2025);

  Widget build(GlobalKey<FormFieldState<DateTime>> key, {DateTime? initial}) =>
      TranslationProvider(
        child: MaterialApp(
          home: Material(
            child: DateFormField(
              key: key,
              labelText: 'Date',
              initialValue: initial,
            ),
          ),
        ),
      );

  testWidgets('shows the initial value.', (tester) async {
    final key = GlobalKey<FormFieldState<DateTime>>();
    await tester.pumpWidget(build(key, initial: date));

    expect(key.currentState!.value, date);
    final text = tester.widget<TextField>(find.byType(TextField));
    expect(text.controller!.text, '01/01/2025');
  });

  testWidgets('updates the value when a date is picked.', (tester) async {
    final key = GlobalKey<FormFieldState<DateTime>>();
    await withClock(.fixed(date), () async {
      await tester.pumpWidget(build(key));
      await tester.tap(find.byType(TextField));
      await tester.pump();
    });

    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('2'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pump();

    expect(key.currentState!.value, DateTime(2025, 1, 2));
    final text = tester.widget<TextField>(find.byType(TextField));
    expect(text.controller!.text, '01/02/2025');
  });
}

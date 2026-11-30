import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/date_form_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final date = DateTime(2025);

  Widget build(
    GlobalKey<FormFieldState<DateTime>> key, {
    DateTime? initial,
    FormFieldValidator<DateTime>? validator,
  }) => TranslationProvider(
    child: MaterialApp(
      home: Material(
        child: DateFormField(
          key: key,
          labelText: 'Date',
          initialValue: initial,
          validator: validator,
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

  final today = DateTime(2026, 11, 29);

  Future<DatePickerDialog> open(
    WidgetTester tester, {
    GlobalKey<FormFieldState<DateTime>>? key,
    DateTime? initial,
  }) async {
    await withClock(.fixed(today.add(const Duration(hours: 15))), () async {
      await tester.pumpWidget(
        build(key ?? GlobalKey<FormFieldState<DateTime>>(), initial: initial),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
    });

    return tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
  }

  testWidgets('updates the value when a date is picked.', (tester) async {
    final key = GlobalKey<FormFieldState<DateTime>>();
    await open(tester, key: key);

    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('2'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pump();

    expect(key.currentState!.value, DateTime(2026, 11, 2));
    final text = tester.widget<TextField>(find.byType(TextField));
    expect(text.controller!.text, '11/02/2026');
  });

  testWidgets('keeps the value when the picker is cancelled.', (
    tester,
  ) async {
    final key = GlobalKey<FormFieldState<DateTime>>();
    await open(tester, key: key, initial: date);

    await tester.tap(find.text('Cancel'));
    await tester.pump();

    expect(key.currentState!.value, date);
    final text = tester.widget<TextField>(find.byType(TextField));
    expect(text.controller!.text, '01/01/2025');
  });

  group('picker', () {
    testWidgets('opens on the current value.', (tester) async {
      final dialog = await open(tester, initial: DateTime(1990, 3, 7));

      expect(dialog.initialDate, DateTime(1990, 3, 7));
    });

    testWidgets('opens on today without a value.', (tester) async {
      final dialog = await open(tester);

      expect(dialog.initialDate, today);
    });

    testWidgets('opens on today when the value lies in the future.', (
      tester,
    ) async {
      final dialog = await open(tester, initial: DateTime(2030));

      expect(dialog.initialDate, today);
    });

    testWidgets('allows dates from 1900 to today.', (tester) async {
      final dialog = await open(tester);

      expect(dialog.firstDate, DateTime(1900));
      expect(dialog.lastDate, today);
    });
  });

  testWidgets('shows the validation error.', (tester) async {
    final key = GlobalKey<FormFieldState<DateTime>>();
    await tester.pumpWidget(
      build(key, validator: (value) => value == null ? 'required' : null),
    );

    key.currentState!.validate();
    await tester.pump();

    expect(find.text('required'), findsOneWidget);
  });
}

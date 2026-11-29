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
    await withClock(.fixed(DateTime(2025, 1, 31)), () async {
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

  group('picker', () {
    final today = DateTime(2026, 11, 29);

    Future<DatePickerDialog> open(
      WidgetTester tester, {
      DateTime? initial,
    }) async {
      await withClock(.fixed(today.add(const Duration(hours: 15))), () async {
        await tester.pumpWidget(
          build(GlobalKey<FormFieldState<DateTime>>(), initial: initial),
        );
        await tester.tap(find.byType(TextField));
        await tester.pump();
      });

      return tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    }

    testWidgets('opens on the current value.', (tester) async {
      final dialog = await open(tester, initial: DateTime(1990, 3, 7));

      expect(dialog.initialDate, DateTime(1990, 3, 7));
    });

    testWidgets('opens on today without a value.', (tester) async {
      final dialog = await open(tester);

      expect(dialog.initialDate, today);
    });

    testWidgets('opens on today if the value lies in the future.', (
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

    testWidgets('keeps the value when the picker is cancelled.', (
      tester,
    ) async {
      final key = GlobalKey<FormFieldState<DateTime>>();
      await withClock(.fixed(today), () async {
        await tester.pumpWidget(build(key, initial: date));
        await tester.tap(find.byType(TextField));
        await tester.pump();
      });

      await tester.tap(find.text('Cancel'));
      await tester.pump();

      expect(key.currentState!.value, date);
      final text = tester.widget<TextField>(find.byType(TextField));
      expect(text.controller!.text, '01/01/2025');
    });
  });

  testWidgets('shows the validation error.', (tester) async {
    final key = GlobalKey<FormFieldState<DateTime>>();
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Material(
            child: DateFormField(
              key: key,
              labelText: 'Date',
              validator: (value) => value == null ? 'required' : null,
            ),
          ),
        ),
      ),
    );

    key.currentState!.validate();
    await tester.pump();

    expect(find.text('required'), findsOneWidget);
  });
}

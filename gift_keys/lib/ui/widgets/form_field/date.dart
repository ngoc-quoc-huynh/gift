import 'dart:async';

import 'package:clock/clock.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/utils/date_time_extension.dart';
import 'package:material_ui/material_ui.dart';

class DateFormField extends FormField<DateTime> {
  new({
    required String labelText,
    super.initialValue,
    super.onSaved,
    super.validator,
    super.key,
  }) : super(
         builder: (field) => _Body(field: field, labelText: labelText),
       );
}

class const _Body({
  required final FormFieldState<DateTime> field,
  required final String labelText,
}) extends StatefulWidget {
  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState() extends State<_Body> {
  final _controller = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateText();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: const Icon(Icons.date_range),
        errorText: widget.field.errorText,
      ),
      onTap: () => unawaited(_pick()),
    );
  }

  Future<void> _pick() async {
    final date = await showDatePicker(
      context: context,
      initialDate: clock.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(3000),
      fieldLabelText: widget.labelText,
      locale: TranslationProvider.of(context).flutterLocale,
    );
    if (mounted && date != null) {
      widget.field.didChange(date);
      _updateText();
    }
  }

  void _updateText() => _controller.text =
      widget.field.value?.formatDate(context.t.$meta.locale) ?? '';
}

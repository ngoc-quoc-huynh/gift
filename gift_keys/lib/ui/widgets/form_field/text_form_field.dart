import 'package:material_ui/material_ui.dart';

class const CustomTextFormField({
  required final IconData icon,
  required final String label,
  required final TextInputAction textInputAction,
  required final FormFieldValidator<String> validator,
  final TextCapitalization textCapitalization = .none,
  final List<String>? autofillHints,
  final String? initialValue,
  final TextInputType? keyboardType,
  final FormFieldSetter<String>? onSaved,
  final VoidCallback? onSubmitted,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      autofillHints: autofillHints,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      validator: validator,
      onSaved: onSaved,
      onFieldSubmitted: (_) => onSubmitted?.call(),
    );
  }
}

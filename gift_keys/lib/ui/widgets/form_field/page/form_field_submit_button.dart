import 'package:material_ui/material_ui.dart';

sealed class const FormFieldSubmitButton({super.key}) extends StatelessWidget {
  const factory loading() = _Loading;

  const factory normal({
    required String buttonTitle,
    required VoidCallback onPressed,
  }) = _Normal;
}

final class const _Loading() extends FormFieldSubmitButton {
  @override
  Widget build(BuildContext context) {
    return const FilledButton(
      onPressed: null,
      child: CircularProgressIndicator(),
    );
  }
}

final class const _Normal({
  required final String buttonTitle,
  required final VoidCallback onPressed,
}) extends FormFieldSubmitButton {
  @override
  Widget build(BuildContext context) {
    return FilledButton(onPressed: onPressed, child: Text(buttonTitle));
  }
}

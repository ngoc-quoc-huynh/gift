import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class const RadioDialogOption<T>({
  required final String title,
  required final T value,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Sizes.horizontalPadding,
      ),
      title: Text(title),
      value: value,
    );
  }
}

import 'package:gift_box_satisfactory/static/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class RadioDialogOption<T> extends StatelessWidget {
  const RadioDialogOption({
    required this.title,
    required this.value,
    super.key,
  });

  final String title;
  final T value;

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

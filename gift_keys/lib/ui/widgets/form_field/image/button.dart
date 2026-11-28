import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:material_ui/material_ui.dart';

class const ImagePickerButton({
  required final VoidCallback onImagePicked,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onImagePicked,
      child: Text(context.t.widgets.form.image.add),
    );
  }
}

import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:material_ui/material_ui.dart';

class ImagePickerButton extends StatelessWidget {
  const ImagePickerButton({required this.onImagePicked, super.key});

  final VoidCallback onImagePicked;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onImagePicked,
      child: Text(context.t.widgets.form.image.add),
    );
  }
}

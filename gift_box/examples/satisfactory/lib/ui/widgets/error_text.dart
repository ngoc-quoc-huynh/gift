import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const ErrorText({required final String text, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: .center,
        style: context.textTheme.bodyLarge,
      ),
    );
  }
}

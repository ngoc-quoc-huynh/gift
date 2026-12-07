import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class const MaxWidthBox({
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Sizes.maxWidgetWidthConstraint,
        ),
        child: child,
      ),
    );
  }
}

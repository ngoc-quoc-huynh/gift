import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const FadeBox({required final Widget child, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = context.screenWidth;

    return LayoutBuilder(
      builder: (context, constraints) => OverflowBox(
        maxWidth: screenWidth,
        child: Opacity(
          opacity: constraints.maxWidth / screenWidth,
          child: child,
        ),
      ),
    );
  }
}

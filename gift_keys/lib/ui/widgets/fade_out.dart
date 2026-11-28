import 'dart:math';

import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const FadeBox({required final Widget child, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = context.screenSize.width;

    return LayoutBuilder(
      builder: (context, constraints) => OverflowBox(
        maxWidth: screenWidth,
        child: Opacity(
          opacity: _computeOpacity(constraints.maxWidth, screenWidth),
          child: child,
        ),
      ),
    );
  }

  double _computeOpacity(double maxWidth, double screenWidth) =>
      max(0, maxWidth + screenWidth - screenWidth) / screenWidth;
}

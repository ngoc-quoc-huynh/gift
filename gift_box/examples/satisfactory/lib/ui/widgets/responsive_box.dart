import 'package:material_ui/material_ui.dart';

class const ResponsiveBox({required final Widget child, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: child,
    );
  }
}

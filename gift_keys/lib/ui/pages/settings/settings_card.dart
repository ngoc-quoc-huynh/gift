import 'package:material_ui/material_ui.dart';

class const SettingsCard({required final List<Widget> children, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const Divider(indent: 10, endIndent: 10),
            child,
          ],
        ],
      ),
    );
  }
}

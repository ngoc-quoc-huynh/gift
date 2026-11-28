import 'package:material_ui/material_ui.dart';

class const SettingsCard({required final List<Widget> children, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: List<Widget>.generate(
          children.length * 2 - 1,
          (index) => switch (index.isEven) {
            true => children[index ~/ 2],
            false => const Divider(indent: 10, endIndent: 10),
          },
        ),
      ),
    );
  }
}

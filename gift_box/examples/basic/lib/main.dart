import 'package:material_ui/material_ui.dart';

void main() => runApp(const App());

class const App({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gift Box',
      home: Scaffold(
        appBar: AppBar(title: const Text('Gift Box')),
        body: const Center(child: Text('Your gift is on its way.')),
      ),
    );
  }
}

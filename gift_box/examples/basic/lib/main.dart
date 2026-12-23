import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/pages/timer/timer_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Injector.setup();
  runApp(const App());
}

class const App({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'Gift Box',
    home: TimerPage(),
  );
}

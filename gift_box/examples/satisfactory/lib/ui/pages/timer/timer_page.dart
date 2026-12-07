import 'package:gift_box_satisfactory/ui/pages/timer/timer_countdown.dart';
import 'package:gift_box_satisfactory/ui/pages/timer/timer_image_carousel.dart';
import 'package:material_ui/material_ui.dart';

class const TimerPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Stack(
        children: [
          TimerImageCarousel(),
          Center(
            child: TimerCountdown(),
          ),
        ],
      ),
    );
  }
}

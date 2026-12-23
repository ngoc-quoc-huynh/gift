import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/pages/gift/gift_page.dart';
import 'package:gift_box_basic/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';

class const TimerPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keeps the light digits readable until the photos have loaded.
      backgroundColor: ColorScheme.of(context).primary,
      body: Stack(
        children: [
          BlocProvider<ImagesCubit>(
            create: (_) => Injector.instance<ImagesCubit>()..load().unawaited(),
            child: const ImageCarousel(
              imageDuration: Duration(seconds: 5),
              animationDuration: Duration(milliseconds: 500),
            ),
          ),
          Center(
            child: Padding(
              padding: const .all(16),
              child: BlocProvider<CountdownCubit>(
                create: (_) =>
                    Injector.instance<CountdownCubit>()
                      ..watch(Config.countdownEnd).unawaited(),
                child: Countdown(
                  label: "Time's up",
                  onPressed: () => _openGiftPage(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openGiftPage(BuildContext context) => Navigator.pushReplacement(
    context,
    MaterialPageRoute<void>(builder: (_) => const GiftPage()),
  ).unawaited();
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';

class const TimerImageCarousel({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<ImagesCubit>(
      create: (_) => Injector.instance<ImagesCubit>()..load().unawaited(),
      child: const ImageCarousel(
        imageDuration: Config.carouselImageDuration,
        animationDuration: Config.carouselAnimationDuration,
      ),
    );
  }
}

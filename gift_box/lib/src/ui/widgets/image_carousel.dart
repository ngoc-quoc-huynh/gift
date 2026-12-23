import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/ui/blocs/image_carousel/image_carousel_cubit.dart';
import 'package:gift_box/src/ui/blocs/images/images_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Slides through the images of the [ImagesCubit] above it.
class const ImageCarousel({
  required final Duration imageDuration,
  required final Duration animationDuration,
  super.key,
}) extends StatefulWidget {
  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState() extends State<ImageCarousel> {
  final _controller = CarouselController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImagesCubit, ImagesState>(
      builder: (context, state) => switch (state) {
        ImagesLoadInProgress() ||
        ImagesLoadOnSuccess(paths: []) => const SizedBox.shrink(),
        ImagesLoadOnSuccess(:final paths) => BlocProvider<ImageCarouselCubit>(
          create: (_) => ImageCarouselCubit()..init(widget.imageDuration),
          child: LayoutBuilder(
            builder: (context, constraints) =>
                BlocListener<ImageCarouselCubit, int>(
                  // animateToItem stops at the last image instead of wrapping.
                  listener: (_, count) => _showImage(count % paths.length),
                  child: IgnorePointer(
                    child: CarouselView(
                      controller: _controller,
                      itemExtent: constraints.maxWidth,
                      padding: .zero,
                      shape: const RoundedRectangleBorder(),
                      enableSplash: false,
                      itemSnapping: true,
                      infinite: true,
                      children: paths.map(_Item.new).toList(),
                    ),
                  ),
                ),
          ),
        ),
      },
    );
  }

  void _showImage(int index) => _controller.animateToItem(
    index,
    duration: switch (MediaQuery.disableAnimationsOf(context)) {
      false => widget.animationDuration,
      // An instant cut, because the duration must be above zero.
      true => const Duration(milliseconds: 1),
    },
    curve: Curves.easeInOut,
  );
}

class const _Item(final String path) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(path),
          fit: .cover,
          colorFilter: switch (Theme.brightnessOf(context)) {
            .light => null,
            .dark => .mode(Colors.black.withValues(alpha: 0.2), .darken),
          },
        ),
      ),
    );
  }
}

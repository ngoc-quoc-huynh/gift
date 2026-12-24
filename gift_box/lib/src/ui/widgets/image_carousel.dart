import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/ui/blocs/images/images_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Slides through the images of the [ImagesCubit] above it.
class const ImageCarousel({
  required final Duration imageDuration,
  required final Duration animationDuration,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocBuilder<ImagesCubit, ImagesState>(
    builder: (context, state) => switch (state) {
      ImagesLoadInProgress() ||
      ImagesLoadOnSuccess(paths: []) => const SizedBox.shrink(),
      ImagesLoadOnSuccess(:final paths) => _Slides(
        paths,
        imageDuration,
        animationDuration,
        key: ValueKey((paths, imageDuration)),
      ),
    },
  );
}

class const _Slides(
  final List<String> paths,
  final Duration imageDuration,
  final Duration animationDuration, {
  super.key,
}) extends StatefulWidget {
  @override
  State<_Slides> createState() => _SlidesState();
}

class _SlidesState() extends State<_Slides> {
  final _controller = CarouselController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.paths.length > 1) {
      _timer = Timer.periodic(widget.imageDuration, (timer) {
        // animateToItem stops at the last image instead of wrapping.
        _showImage(timer.tick % widget.paths.length);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => IgnorePointer(
      child: CarouselView(
        controller: _controller,
        itemExtent: constraints.maxWidth,
        padding: .zero,
        shape: const RoundedRectangleBorder(),
        enableSplash: false,
        itemSnapping: true,
        infinite: true,
        children: widget.paths.map(_Item.new).toList(),
      ),
    ),
  );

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

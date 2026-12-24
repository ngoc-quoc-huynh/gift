import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/ui/blocs/images/images_cubit.dart';
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/src/ui/utils/image_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Slides through the images of the [ImagesCubit] above it.
class const ImageCarousel({
  /// Reports muted colors from the lower third of the visible photos as they
  /// slide.
  required final ValueChanged<CountdownColors> onColorsChanged,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocBuilder<ImagesCubit, ImagesState>(
    builder: (context, state) => switch (state) {
      ImagesLoadInProgress() ||
      ImagesLoadOnSuccess(paths: []) => const SizedBox.shrink(),
      ImagesLoadOnSuccess(:final paths) => LayoutBuilder(
        builder: (context, constraints) {
          // Android can report an empty viewport before the first layout.
          if (constraints.biggest.isEmpty) {
            return const SizedBox.shrink();
          }

          return _Slides(
            paths,
            constraints.biggest,
            onColorsChanged,
            key: ValueKey(paths),
          );
        },
      ),
    },
  );
}

class const _Slides(
  final List<String> paths,
  final Size viewport,
  final ValueChanged<CountdownColors> onColorsChanged, {
  super.key,
}) extends StatefulWidget {
  @override
  State<_Slides> createState() => _SlidesState();
}

class _SlidesState() extends State<_Slides> {
  final _controller = CarouselController();
  final _colors = <int, CountdownColors>{};
  // Share each photo's read across swipes.
  final _reads = <int, Future<void>>{};
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Flutter empties the image cache when the app goes to the background. The
    // timer starts over on return, so the photos load before the next slide.
    _lifecycle = AppLifecycleListener(
      onHide: () => _timer?.cancel(),
      onShow: () {
        _startTimer();
        unawaited(_loadImages());
      },
    );
    _startTimer();
    _loadAfterLayout();
  }

  @override
  void didUpdateWidget(_Slides oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.viewport.aspectRatio != oldWidget.viewport.aspectRatio) {
      _colors.clear();
      _reads.clear();
      _loadAfterLayout();
    }
  }

  void _loadAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_loadImages()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.viewport.width;
    return ExcludeSemantics(
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CarouselView(
          controller: _controller,
          itemExtent: width,
          shrinkExtent: MediaQuery.disableAnimationsOf(context) ? width : 0,
          padding: .zero,
          shape: const RoundedRectangleBorder(),
          enableSplash: false,
          itemSnapping: true,
          infinite: widget.paths.length > 1,
          itemClipBehavior: .hardEdge,
          children: [
            for (final path in widget.paths)
              OverflowBox(
                minWidth: width,
                maxWidth: width,
                child: Image.asset(
                  path,
                  fit: .cover,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Not a controller listener: it also fires during layout on rotation.
  bool _onScroll(ScrollNotification notification) {
    switch (notification) {
      case ScrollStartNotification():
        _timer?.cancel();
      case ScrollUpdateNotification():
        _reportColors();
      case ScrollEndNotification():
        _startTimer();
        unawaited(_loadImages());
    }
    return false;
  }

  void _startTimer() {
    if (widget.paths.length < 2) {
      return;
    }
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 5), () {
      _controller.animateToItem(
        (_controller.leadingItem + 1) % widget.paths.length,
        // An instant cut, because the duration must be above zero.
        duration: MediaQuery.disableAnimationsOf(context)
            ? const Duration(milliseconds: 1)
            : Durations.extralong4,
        curve: Curves.easeInOutCubicEmphasized,
      );
    });
  }

  Future<void> _loadImages() async {
    if (!mounted) {
      return;
    }
    final current = _controller.leadingItem;
    final count = widget.paths.length;
    final visible = {current, (current + 1) % count, (current - 1) % count};
    for (final index in visible) {
      final image = AssetImage(widget.paths[index]);
      unawaited(precacheImage(image, context, onError: (_, _) {}));
    }

    // Read the photo in front first, then both neighbors together.
    await _loadColors(current);
    // After a swipe, the call for the new photo takes over.
    if (mounted && current == _controller.leadingItem) {
      await Future.wait(visible.map(_loadColors));
    }
  }

  Future<void> _loadColors(int index) => _reads[index] ??= _readColors(index);

  Future<void> _readColors(int index) async {
    final viewport = widget.viewport;
    final image = AssetImage(widget.paths[index]);
    final stream = image.resolve(createLocalImageConfiguration(context));
    final loaded = Completer<ImageInfo?>();
    final listener = ImageStreamListener(
      (photo, _) => loaded.complete(photo),
      onError: (_, _) => loaded.complete(null),
    );
    stream.addListener(listener);
    final photo = await loaded.future.whenComplete(
      () => stream.removeListener(listener),
    );
    if (photo == null) {
      return;
    }
    try {
      if (!mounted) {
        return;
      }
      final colors = await photo.image.readMutedColors(viewport);
      if (!mounted || viewport.aspectRatio != widget.viewport.aspectRatio) {
        return;
      }
      _colors[index] = colors;
    } on Exception {
      // A broken photo keeps the colors of the one before it.
      return;
    } finally {
      photo.dispose();
    }
    _reportColors();
  }

  void _reportColors() {
    final page = _controller.offset / _controller.position.viewportDimension;
    final index = page.floor();
    final count = widget.paths.length;
    final current = _colors[index % count];
    if (current == null) {
      return;
    }
    final next = _colors[(index + 1) % count];
    final t = page - index;
    if (t == 0 || next == null || next == current) {
      widget.onColorsChanged(current);
      return;
    }
    widget.onColorsChanged((
      background: Color.lerp(current.background, next.background, t)!,
      foreground: Color.lerp(current.foreground, next.foreground, t)!,
    ));
  }
}

import 'dart:async';
import 'dart:ui' as ui;

import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/src/ui/utils/image_extension.dart';
import 'package:gift_box/src/ui/utils/image_provider_extension.dart';
import 'package:gift_box/src/ui/widgets/status_bar_shade.dart';
import 'package:material_ui/material_ui.dart';

/// The chosen photo, soft in its lower part.
class const GiftBackdrop({
  required final String? photo,

  /// Builds what stands in front of the photo. The colors come from the theme
  /// until the photo has loaded, and stay so without one.
  required final Widget Function(BuildContext context, CountdownColors colors)
  builder,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Android can report an empty viewport before the first layout.
      if (constraints.biggest.isEmpty) {
        return const SizedBox.shrink();
      }

      return _SoftPhoto(
        photo,
        constraints.biggest,
        builder,
      );
    },
  );
}

class const _SoftPhoto(
  final String? photo,
  final Size viewport,
  final Widget Function(BuildContext context, CountdownColors colors) builder,
) extends StatefulWidget {
  @override
  State<_SoftPhoto> createState() => _SoftPhotoState();
}

class _SoftPhotoState() extends State<_SoftPhoto> {
  ui.Image? _softCopy;
  CountdownColors? _colors;

  @override
  void initState() {
    super.initState();
    _loadAfterLayout();
  }

  @override
  void didUpdateWidget(_SoftPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.viewport != oldWidget.viewport) {
      _loadAfterLayout();
    }
  }

  void _loadAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  @override
  void dispose() {
    _softCopy?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        _colors ?? ColorScheme.of(context).primary.mutedCountdownColors;
    final photo = widget.photo;
    return Stack(
      fit: .expand,
      children: [
        ColoredBox(color: colors.background),
        if (photo != null)
          Image(
            image: AssetImage(photo).decodedFor(widget.viewport),
            fit: .cover,
            excludeFromSemantics: true,
          ),
        AnimatedOpacity(
          opacity: _softCopy == null ? 0 : 1,
          duration: Durations.extralong1,
          curve: Easing.emphasizedDecelerate,
          child: RawImage(image: _softCopy, fit: .fill),
        ),
        const StatusBarShade(),
        widget.builder(context, colors),
      ],
    );
  }

  Future<void> _load() async {
    final path = widget.photo;
    if (!mounted || path == null) {
      return;
    }
    final viewport = widget.viewport;
    final photo = await AssetImage(path)
        .decodedFor(viewport)
        .loadInfo(createLocalImageConfiguration(context));
    if (photo == null) {
      return;
    }
    try {
      if (!mounted || viewport != widget.viewport) {
        return;
      }
      final softCopy = photo.image.drawSoftCopy(viewport);
      setState(() {
        _softCopy?.dispose();
        _softCopy = softCopy;
      });
      final colors = await photo.image.readMutedColors(viewport);
      if (mounted && viewport == widget.viewport) {
        setState(() => _colors = colors);
      }
    } finally {
      photo.dispose();
    }
  }
}

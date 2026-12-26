/// @docImport 'package:gift_box/src/ui/blocs/countdown/countdown_cubit.dart';
/// @docImport 'package:gift_box/src/ui/blocs/images/images_cubit.dart';
library;

import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/src/ui/widgets/countdown/countdown.dart';
import 'package:gift_box/src/ui/widgets/countdown/countdown_labels.dart';
import 'package:gift_box/src/ui/widgets/countdown/image_carousel.dart';
import 'package:gift_box/src/ui/widgets/status_bar_shade.dart';
import 'package:material_ui/material_ui.dart';

/// A countdown that adapts its colors to the photo behind it.
///
/// Provide both cubits above this widget and call [CountdownCubit.watch]
/// and [ImagesCubit.load] to start them. Without photos, the countdown
/// derives its colors from the theme's primary color.
///
/// When time runs out, a button replaces the timer. Tapping it calls
/// [onPressed].
class const PhotoCountdown({
  required final CountdownLabels labels,

  /// Receives the asset path of the photo that covers most of the screen, or
  /// null without photos.
  required final ValueChanged<String?> onPressed,
  super.key,
}) extends StatefulWidget {
  @override
  State<PhotoCountdown> createState() => _PhotoCountdownState();
}

class _PhotoCountdownState() extends State<PhotoCountdown> {
  final _colors = ValueNotifier<CountdownColors?>(null);
  String? _photo;

  @override
  void dispose() {
    _colors.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: .expand,
    children: [
      ImageCarousel(
        onColorsChanged: (colors) => _colors.value = colors,
        onPhotoChanged: (photo) => _photo = photo,
      ),
      const StatusBarShade(),
      SafeArea(
        child: Padding(
          padding: const .fromLTRB(16, 16, 16, 24),
          child: Align(
            alignment: .bottomCenter,
            child: ValueListenableBuilder(
              valueListenable: _colors,
              builder: (context, colors, _) => Countdown(
                colors:
                    colors ??
                    ColorScheme.of(context).primary.mutedCountdownColors,
                labels: widget.labels,
                onPressed: () => widget.onPressed(_photo),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

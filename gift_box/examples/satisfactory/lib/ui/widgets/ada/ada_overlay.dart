import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/widgets/ada/ada_comment.dart';
import 'package:gift_box_satisfactory/ui/widgets/ada/ada_rive.dart';
import 'package:gift_box_satisfactory/ui/widgets/max_width_box.dart';
import 'package:material_ui/material_ui.dart';

class const AdaOverlay({required final Widget child, super.key})
    extends StatefulWidget {
  @override
  State<AdaOverlay> createState() => _AdaOverlayState();
}

class _AdaOverlayState() extends State<AdaOverlay> {
  final _controller = OverlayPortalController();
  double _commentHeight = 0;
  bool _isAnimationComplete = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdaAudioBloc, AdaAudioState>(
      listener: _onAdaAudioStateChanged,
      child: OverlayPortal(
        controller: _controller,
        overlayChildBuilder: (_) => _Overlay(
          commentHeight: _commentHeight,
          isAnimationComplete: _isAnimationComplete,
          onCommentHeightChanged: _onCommentHeightChanged,
          onAnimationEnd: _onAnimationEnd,
        ),
        child: widget.child,
      ),
    );
  }

  void _onAdaAudioStateChanged(BuildContext context, AdaAudioState state) {
    switch (state) {
      case AdaAudioIdle():
        _controller.hide();
        setState(() => _isAnimationComplete = false);
        context.read<MusicTapeBloc>().add(
          const MusicTapeDuckVolumeEvent(isDucked: false),
        );
      case AdaAudioPlaying():
        _controller.show();
        context.read<MusicTapeBloc>().add(
          const MusicTapeDuckVolumeEvent(isDucked: true),
        );
    }
  }

  void _onCommentHeightChanged(double height) =>
      setState(() => _commentHeight = height);

  void _onAnimationEnd() {
    if (_isAnimationComplete) {
      return;
    }
    setState(() => _isAnimationComplete = true);
    context.read<AdaAudioBloc>().add(const AdaAudioPlayMainEvent());
  }
}

class const _Overlay({
  required final double commentHeight,
  required final bool isAnimationComplete,
  required final ValueChanged<double> onCommentHeightChanged,
  required final VoidCallback onAnimationEnd,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaxWidthBox(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: Column(
          mainAxisAlignment: .end,
          children: [
            AdaComment(
              isAnimationComplete: isAnimationComplete,
              onHeightChanged: onCommentHeightChanged,
            ),
            AdaRive(
              commentHeight: commentHeight,
              isAnimationComplete: isAnimationComplete,
              onAnimationEnd: onAnimationEnd,
            ),
          ],
        ),
      ),
    );
  }
}

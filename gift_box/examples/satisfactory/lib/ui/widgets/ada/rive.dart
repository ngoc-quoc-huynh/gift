import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:gift_box_satisfactory/static/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/widgets/rive_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class AdaRive extends StatelessWidget {
  const AdaRive({
    required this.commentHeight,
    required this.isAnimationComplete,
    required this.onAnimationEnd,
    super.key,
  });

  final double commentHeight;
  final bool isAnimationComplete;
  final VoidCallback onAnimationEnd;

  static const _height = 100.0;
  static const _startScale = 1.0;
  static const _endScale = 0.3;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(
        0,
        (-_height / 2) - commentHeight,
      ),
      child: AnimatedScale(
        scale: switch (isAnimationComplete) {
          false => _startScale,
          true => _endScale,
        },
        curve: Sizes.adaAnimationCurve,
        duration: Sizes.adaAnimationDuration,
        child: _Body(onAnimationEnd),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.onAnimationEnd);

  final VoidCallback onAnimationEnd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AdaRive._height,
      child: RivePlayer(
        asset: Asset.satisfactory(),
        artboardName: 'ADA',
        onLoaded: _onInit,
      ),
    );
  }

  void _onInit(StateMachine stateMachine) =>
      stateMachine.addEventListener(_onRiveEvent);

  void _onRiveEvent(Event event) => switch (event.name) {
    'Animation end event' => onAnimationEnd(),
    String() => null,
  };
}

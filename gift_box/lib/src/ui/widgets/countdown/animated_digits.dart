import 'package:material_ui/material_ui.dart';

/// A line of digits in which only the digits that change move.
class const AnimatedDigits(
  final String text, {
  final TextStyle? style,
  super.key,
}) extends StatelessWidget {
  // Cubic approximation of the Material 3 standard fast spatial spring.
  // https://m3.material.io/styles/motion/overview/specs#e3e4f10b-6314-47b7-9051-988066081fa0
  static const _standardFastSpatial = Cubic(0.27, 1.06, 0.18, 1);

  @override
  Widget build(BuildContext context) {
    final digitStyle = style?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisSize: .min,
      children: [
        for (final digit in text.split(''))
          AnimatedSwitcher(
            duration: Durations.medium3,
            switchInCurve: _standardFastSpatial,
            switchOutCurve: _standardFastSpatial.flipped,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: Offset(
                    0,
                    child.key == ValueKey(digit) ? -0.2 : 0.2,
                  ),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              digit,
              key: ValueKey(digit),
              style: digitStyle,
            ),
          ),
      ],
    );
  }
}

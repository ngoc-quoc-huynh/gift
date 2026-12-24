import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

/// Star confetti over [child], unless animations are turned off.
class const GiftConfetti({required final Widget child, super.key})
    extends StatefulWidget {
  @override
  State<GiftConfetti> createState() => _GiftConfettiState();
}

class _GiftConfettiState() extends State<GiftConfetti> {
  final _controller = ConfettiController(duration: const Duration(seconds: 10));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop(clearAllParticles: true);
    } else if (_controller.state != .playing) {
      _controller.play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (minimumSize, maximumSize) = switch (MediaQuery.widthOf(context)) {
      < 600 => (const Size(20, 10), const Size(30, 15)),
      _ => (const Size(60, 30), const Size(90, 45)),
    };
    final primaryColor = ColorScheme.of(context).primary;

    return ConfettiWidget(
      confettiController: _controller,
      blastDirectionality: .explosive,
      emissionFrequency: 0.05,
      numberOfParticles: 20,
      minimumSize: minimumSize,
      maximumSize: maximumSize,
      shouldLoop: true,
      colors: Colors.primaries
          .map((color) => color.harmonizeWith(primaryColor))
          .toList(growable: false),
      createParticlePath: _drawStar,
      child: widget.child,
    );
  }

  Path _drawStar(Size size) {
    const corners = 10;
    final radius = size.width / 2;

    return Path()..addPolygon(
      [
        for (var i = 0; i < corners; i++)
          Offset(radius, radius) +
              Offset.fromDirection(
                2 * pi * i / corners,
                i.isEven ? radius : radius / 2.5,
              ),
      ],
      true,
    );
  }
}

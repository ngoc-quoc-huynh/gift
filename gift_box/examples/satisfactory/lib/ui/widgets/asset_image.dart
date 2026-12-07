import 'package:material_ui/material_ui.dart';

class const CustomAssetImage({
  required final String asset,
  required final double height,
  final bool isDisabled = false,
  super.key,
}) extends StatelessWidget {
  static const _grayscaleMatrix = <double>[
    // @formatter: off
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
    // @formatter: on
  ];

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      height: height,
      fit: .contain,
    );

    return switch (isDisabled) {
      false => image,
      true => ColorFiltered(
        colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
        child: image,
      ),
    };
  }
}

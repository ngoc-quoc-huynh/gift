import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/assets.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/asset_image.dart';
import 'package:material_ui/material_ui.dart';

sealed class const CouponDisplay({required final int amount, super.key})
    extends StatelessWidget {
  const factory animated({
    required int amount,
    Key? key,
  }) = _Animated;

  const factory small({
    required int amount,
    Key? key,
  }) = _Small;

  const factory large({
    required int amount,
    Key? key,
  }) = _Large;
}

class const _Body({
  required final double assetHeight,
  required final Widget Function(TextStyle?) builder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      spacing: 10,
      children: [
        CustomAssetImage(
          asset: Assets.coupon,
          height: assetHeight,
        ),
        builder.call(
          context.textTheme.headlineLarge?.copyWith(
            fontWeight: .w600,
          ),
        ),
      ],
    );
  }
}

class const _Animated({required super.amount, super.key})
    extends CouponDisplay {
  @override
  Widget build(BuildContext context) {
    return _Body(
      assetHeight: 40,
      builder: (style) => AnimatedFlipCounter(
        value: amount,
        prefix: '${context.t.widgets.couponDisplay.prefix} ',
        textStyle: style,
        curve: Curves.easeInOutQuad,
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

class const _Small({required super.amount, super.key}) extends CouponDisplay {
  @override
  Widget build(BuildContext context) {
    return _Body(
      assetHeight: 30,
      builder: (style) => Text(
        context.t.widgets.couponDisplay.amount(n: amount),
        style: style,
      ),
    );
  }
}

class const _Large({required super.amount, super.key}) extends CouponDisplay {
  @override
  Widget build(BuildContext context) {
    return _Body(
      assetHeight: 40,
      builder: (style) => Text(
        context.t.widgets.couponDisplay.amount(n: amount),
        style: style,
      ),
    );
  }
}

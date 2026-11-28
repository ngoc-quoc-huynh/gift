import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:gift_box_satisfactory/static/resources/colors.dart';
import 'package:gift_box_satisfactory/static/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/max_width_box.dart';
import 'package:gift_box_satisfactory/ui/widgets/rive_player.dart';
import 'package:material_ui/material_ui.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  static const _typerAnimationSpeed = Duration(milliseconds: 100);

  @override
  Widget build(BuildContext context) {
    final textStyle = context.textTheme.headlineLarge?.copyWith(
      color: CustomColors.darkGrey,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () => context.goRoute(AppRoute.shopSpecials),
        child: Stack(
          children: [
            RivePlayer(
              asset: Asset.satisfactory(),
              artboardName: 'Awesome Shop',
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Sizes.horizontalPadding,
                  vertical: Sizes.verticalPadding,
                ),
                child: MaxWidthBox(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedTextKit(
                      repeatForever: true,
                      pause: const Duration(seconds: 3),
                      animatedTexts: [
                        TyperAnimatedText(
                          context.t.pages.shop.volumeUp,
                          textStyle: textStyle,
                          speed: _typerAnimationSpeed,
                        ),
                        TyperAnimatedText(
                          context.t.pages.shop.tap,
                          textAlign: TextAlign.center,
                          textStyle: textStyle,
                          speed: _typerAnimationSpeed,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

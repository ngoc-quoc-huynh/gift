import 'package:file/file.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key_metas/item/image.dart';
import 'package:gift_keys/ui/router/routes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/utils/date_time_extension.dart';
import 'package:gift_keys/ui/widgets/fade_out.dart';
import 'package:gift_keys/ui/widgets/frosted_card.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMetaItem({
  required final GiftKeyMeta meta,
  required final File image,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final brightness = theme.brightness;
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final textColor = switch (brightness) {
      .light => colorScheme.surface,
      .dark => colorScheme.inverseSurface,
    };

    return InkWell(
      onTap: () => context.goRoute(
        Routes.keyPage,
        pathParameters: {'id': meta.id.toString()},
      ),
      child: KeyMetaImageBackground(
        image: image,
        child: FadeBox(
          child: Center(
            child: ResponsiveBox(
              child: FrostedCard(
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      meta.name,
                      style: textTheme.displayLarge?.copyWith(color: textColor),
                    ),
                    Text(
                      meta.birthday.formatDate(context.t.$meta.locale),
                      style: textTheme.displaySmall?.copyWith(color: textColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
